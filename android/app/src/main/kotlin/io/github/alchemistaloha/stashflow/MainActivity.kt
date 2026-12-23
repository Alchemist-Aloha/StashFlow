package io.github.alchemistaloha.stashflow

import android.app.PictureInPictureParams
import android.app.UiModeManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.provider.Settings
import android.util.Rational
import android.util.Log
import android.view.KeyEvent
import android.view.ViewConfiguration
import androidx.activity.OnBackPressedCallback
import androidx.core.content.FileProvider
import io.flutter.embedding.engine.FlutterEngine
import com.ryanheise.audioservice.AudioServiceFragmentActivity
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.math.roundToInt

open class MainActivity : AudioServiceFragmentActivity() {
	private val pipChannel = "stash_app_flutter/pip"
	private val appUpdateChannel = "stash_app_flutter/app_update"
	private val volumeChannel = "stash_app_flutter/media_volume"
	private val androidTvChannel = "stash_app_flutter/android_tv"
	private val recentsPreviewChannel = "stash_app_flutter/recents_preview"
	private var channel: MethodChannel? = null
	private val recentsCover = RecentsPreviewCover(this)
	private var tvChannel: MethodChannel? = null
	private var pendingMediaVolumeSteps = 0.0
	// Set by Dart while a scene plays locally and auto-PiP is on.
	private var autoPipRatio: Rational? = null
	private var tvBackDownTime: Long? = null
	private var tvPlatformBackRegistered = false

	override fun onCreate(savedInstanceState: Bundle?) {
		super.onCreate(savedInstanceState)
		applyRecentsScreenshotPolicy()
		recentsCover.register()
	}

	override fun onDestroy() {
		recentsCover.unregister()
		super.onDestroy()
	}

	override fun onWindowFocusChanged(hasFocus: Boolean) {
		super.onWindowFocusChanged(hasFocus)
		if (hasFocus) recentsCover.hide()
	}

	override fun onPostResume() {
		super.onPostResume()
		if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
			!isAndroidTvDevice() || tvPlatformBackRegistered) return

		// Install after Flutter's fragment attaches. Android can invoke Back
		// before delivering a cancelled ACTION_UP to the activity.
		tvPlatformBackRegistered = true
		onBackPressedDispatcher.addCallback(this, object : OnBackPressedCallback(true) {
			override fun handleOnBackPressed() {
				val downTime = tvBackDownTime
				if (downTime != null) {
					finishTvBackPress(downTime, SystemClock.uptimeMillis())
				} else {
					// Leave non-key Back and Flutter's SystemNavigator.pop
					// to the normal dispatcher.
					isEnabled = false
					try {
						onBackPressedDispatcher.onBackPressed()
					} finally {
						isEnabled = true
					}
				}
			}
		})
	}

	override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
		super.configureFlutterEngine(flutterEngine)

		channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, pipChannel)
		channel?.setMethodCallHandler { call, result ->
			when (call.method) {
				"enterPictureInPicture" -> {
					val numerator = call.argument<Int>("numerator") ?: 1
					val denominator = call.argument<Int>("denominator") ?: 1
					result.success(enterPipMode(numerator, denominator))
				}
				"updatePictureInPictureAspectRatio" -> {
					val numerator = call.argument<Int>("numerator") ?: 0
					val denominator = call.argument<Int>("denominator") ?: 0
					result.success(updatePipAspectRatio(numerator, denominator))
				}
				"setAutoPip" -> {
					val numerator = call.argument<Int>("numerator") ?: 0
					val denominator = call.argument<Int>("denominator") ?: 0
					result.success(setAutoPip(call.argument<Boolean>("enabled") == true, numerator, denominator))
				}
				"getPrimaryAbi" -> {
					result.success(Build.SUPPORTED_ABIS.firstOrNull())
				}
				else -> result.notImplemented()
			}
		}

		MethodChannel(flutterEngine.dartExecutor.binaryMessenger, appUpdateChannel)
			.setMethodCallHandler { call, result ->
				when (call.method) {
					"canRequestPackageInstalls" -> result.success(canInstallPackages())
					"installApk" -> {
						val path = call.argument<String>("path")
						if (path.isNullOrEmpty()) {
							result.error("invalid_path", "APK path is required.", null)
						} else {
							result.success(installApk(File(path)))
						}
					}
					else -> result.notImplemented()
				}
			}

		MethodChannel(flutterEngine.dartExecutor.binaryMessenger, volumeChannel)
			.setMethodCallHandler { call, result ->
				when (call.method) {
					"adjustMediaVolume" -> {
						val delta = call.argument<Double>("delta")
						if (delta == null || !delta.isFinite()) {
							result.error("invalid_volume", "Volume delta must be a finite number.", null)
						} else {
							result.success(adjustMediaVolume(delta))
						}
					}
					else -> result.notImplemented()
				}
			}

		MethodChannel(flutterEngine.dartExecutor.binaryMessenger, recentsPreviewChannel)
			.setMethodCallHandler { call, result ->
				when (call.method) {
					"setMode" -> {
						recentsPreviewMode = when (call.arguments) {
							"normal" -> RecentsPreviewMode.NORMAL
							"blurred" -> RecentsPreviewMode.BLURRED
							else -> RecentsPreviewMode.HIDDEN
						}
						applyRecentsScreenshotPolicy()
						result.success(null)
					}
					else -> result.notImplemented()
				}
			}

		tvChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, androidTvChannel)
		tvChannel?.setMethodCallHandler { call, result ->
			when (call.method) {
				"isAndroidTv" -> result.success(isAndroidTvDevice())
				else -> result.notImplemented()
			}
		}
	}

	internal open fun isAndroidTvDevice(): Boolean {
		val uiModeManager = getSystemService(Context.UI_MODE_SERVICE) as? UiModeManager
		if (uiModeManager?.currentModeType == Configuration.UI_MODE_TYPE_TELEVISION) {
			return true
		}
		if ((resources.configuration.uiMode and Configuration.UI_MODE_TYPE_MASK) ==
			Configuration.UI_MODE_TYPE_TELEVISION
		) {
			return true
		}
		return packageManager.hasSystemFeature(PackageManager.FEATURE_LEANBACK)
	}

	internal open fun onTvLongBack() {
		tvChannel?.invokeMethod("onLongBack", null)
	}

	@Suppress("DEPRECATION")
	internal open fun dispatchTvShortBack() {
		// The activity already owns this TV key press. Send one popRoute to
		// Flutter instead of re-entering the AndroidX Back gesture dispatcher.
		super.onBackPressed()
	}

	override fun dispatchKeyEvent(event: KeyEvent): Boolean {
		if (!isAndroidTvDevice() || event.keyCode != KeyEvent.KEYCODE_BACK) {
			return super.dispatchKeyEvent(event)
		}
		return handleTvBackKeyEvent(event)
	}

	private fun handleTvBackKeyEvent(event: KeyEvent): Boolean {
		return when (event.action) {
			KeyEvent.ACTION_DOWN -> {
				if (event.repeatCount == 0) tvBackDownTime = event.downTime
				true
			}
			KeyEvent.ACTION_UP -> {
				val downTime = tvBackDownTime
				if (downTime == event.downTime && !event.isCanceled) {
					finishTvBackPress(event.downTime, event.eventTime)
				} else {
					tvBackDownTime = null
				}
				true
			}
			else -> super.dispatchKeyEvent(event)
		}
	}

	private fun finishTvBackPress(downTime: Long, upTime: Long) {
		tvBackDownTime = null
		val timeoutMs = ViewConfiguration.getLongPressTimeout().toLong().coerceAtLeast(400L)
		if (upTime - downTime >= timeoutMs) {
			onTvLongBack()
		} else {
			dispatchTvShortBack()
		}
	}

	override fun onResume() {
		super.onResume()
		recentsCover.hide()
	}

	override fun onPause() {
		tvBackDownTime = null
		recentsCover.onPause()
		super.onPause()
	}

	internal fun canInstallPackages(): Boolean =
		Build.VERSION.SDK_INT < Build.VERSION_CODES.O || packageManager.canRequestPackageInstalls()

	/**
	 * Opens the system installer for an APK inside the app_update cache folder.
	 *
	 * Returns "permission_required" after opening the per-app "install unknown
	 * apps" settings screen when that permission is missing, "started" when the
	 * installer opens, and "failed" otherwise.
	 */
	internal fun installApk(apk: File): String {
		val updateDirectory = File(cacheDir, "app_update").canonicalFile
		val canonicalApk = apk.canonicalFile
		if (canonicalApk.parentFile != updateDirectory || !canonicalApk.isFile) {
			Log.w("StashFlow", "Rejected update APK outside the update cache")
			return "failed"
		}
		if (!canInstallPackages()) {
			return try {
				startActivity(
					Intent(
						Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
						Uri.parse("package:$packageName"),
					),
				)
				"permission_required"
			} catch (error: Throwable) {
				Log.w("StashFlow", "Failed to open install permission settings", error)
				"failed"
			}
		}
		return try {
			val uri = FileProvider.getUriForFile(this, "$packageName.app_update", canonicalApk)
			val intent = Intent(Intent.ACTION_VIEW)
				.setDataAndType(uri, "application/vnd.android.package-archive")
				.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
			startActivity(intent)
			"started"
		} catch (error: Throwable) {
			Log.w("StashFlow", "Failed to open the package installer", error)
			"failed"
		}
	}

	internal fun adjustMediaVolume(delta: Double): Double? = try {
		val audioManager = getSystemService(Context.AUDIO_SERVICE) as? AudioManager ?: return null
		val maximum = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
		if (maximum <= 0) return null

		pendingMediaVolumeSteps += delta * maximum
		val adjustment = pendingMediaVolumeSteps.roundToInt()
		val current = audioManager.getStreamVolume(AudioManager.STREAM_MUSIC)
		val unclampedTarget = current + adjustment
		val target = unclampedTarget.coerceIn(0, maximum)
		pendingMediaVolumeSteps = if (target == unclampedTarget) {
			pendingMediaVolumeSteps - adjustment
		} else {
			0.0
		}
		audioManager.setStreamVolume(
			AudioManager.STREAM_MUSIC,
			target,
			AudioManager.FLAG_SHOW_UI,
		)
		audioManager.getStreamVolume(AudioManager.STREAM_MUSIC).toDouble() / maximum
	} catch (error: Throwable) {
		Log.w("StashFlow", "Failed to adjust media volume", error)
		null
	}

	private fun enterPipMode(numerator: Int, denominator: Int): Boolean {
		if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
			return false
		}
		return try {
			enterPictureInPictureMode(pipParams(numerator, denominator))
		} catch (error: Throwable) {
			Log.w("StashFlow", "Failed to enter picture-in-picture", error)
			false
		}
	}

	/** Android 12+ lets the system enter PiP itself; older versions use [onUserLeaveHint]. */
	private fun setAutoPip(enabled: Boolean, numerator: Int, denominator: Int): Boolean {
		if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
		autoPipRatio = if (enabled && numerator > 0 && denominator > 0) Rational(numerator, denominator) else null
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
			return try {
				val builder = PictureInPictureParams.Builder().setAutoEnterEnabled(autoPipRatio != null)
				autoPipRatio?.let { builder.setAspectRatio(it) }
				setPictureInPictureParams(builder.build())
				true
			} catch (error: Throwable) {
				Log.w("StashFlow", "Failed to update auto picture-in-picture", error)
				false
			}
		}
		return true
	}

	override fun onUserLeaveHint() {
		super.onUserLeaveHint()
		val ratio = autoPipRatio ?: return
		if (Build.VERSION.SDK_INT in Build.VERSION_CODES.O until Build.VERSION_CODES.S && !isInPictureInPictureMode) {
			enterPipMode(ratio.numerator, ratio.denominator)
		}
	}

	internal fun updatePipAspectRatio(numerator: Int, denominator: Int): Boolean {
		if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O || !isInPictureInPictureMode) {
			return false
		}
		return try {
			setPictureInPictureParams(pipParams(numerator, denominator))
			true
		} catch (error: Throwable) {
			Log.w("StashFlow", "Failed to update picture-in-picture aspect ratio", error)
			false
		}
	}

	@android.annotation.TargetApi(Build.VERSION_CODES.O)
	private fun pipParams(numerator: Int, denominator: Int): PictureInPictureParams {
		require(numerator > 0 && denominator > 0)
		val ratio = numerator.toDouble() / denominator
		require(ratio in (1.0 / 2.39)..2.39)
		val builder = PictureInPictureParams.Builder()
			.setAspectRatio(Rational(numerator, denominator))
		// Params replace the activity's previous ones; keep auto-enter as Dart last set it.
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) builder.setAutoEnterEnabled(autoPipRatio != null)
		return builder.build()
	}

	internal fun applyRecentsScreenshotPolicy() {
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
			setRecentsScreenshotEnabledCompat(recentsPreviewMode == RecentsPreviewMode.NORMAL)
		}
	}

	internal open fun setRecentsScreenshotEnabledCompat(enabled: Boolean) {
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
			setRecentsScreenshotEnabled(enabled)
		}
	}

	override fun onPictureInPictureModeChanged(isInPictureInPictureMode: Boolean, newConfig: Configuration) {
		super.onPictureInPictureModeChanged(isInPictureInPictureMode, newConfig)
		if (isInPictureInPictureMode) recentsCover.hide()
		channel?.invokeMethod("pipModeChanged", isInPictureInPictureMode)
	}

	internal companion object {
		// audio_service keeps the Flutter engine across activity re-creation, so
		// a new activity must reuse the choice Dart already sent.
		var recentsPreviewMode = RecentsPreviewMode.HIDDEN
	}
}
