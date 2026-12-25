package io.github.alchemistaloha.stashflow

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Bitmap
import android.graphics.RenderEffect
import android.graphics.Shader
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.os.Looper
import android.util.Log
import android.util.TypedValue
import android.view.PixelCopy
import android.view.SurfaceView
import android.view.View
import android.view.ViewGroup
import android.widget.ImageView
import androidx.core.content.ContextCompat
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

internal enum class RecentsPreviewMode { HIDDEN, BLURRED, NORMAL }

/**
 * Covers the app with a blurred or blank view for the recent-apps screen.
 *
 * The recents card is the live window while the app is still resumed, and a
 * stored screenshot taken a few frames after pause otherwise. This is native
 * because a Flutter frame is too late for that screenshot.
 */
internal class RecentsPreviewCover(private val activity: MainActivity) {
	private val main = Handler(Looper.getMainLooper())
	private var cover: ImageView? = null

	private val receiver = object : BroadcastReceiver() {
		override fun onReceive(context: Context, intent: Intent) {
			if (intent.getStringExtra("reason") !in LEAVING_REASONS) return
			// Another app may keep focus in split screen, so nothing would lift it.
			if (activity.isInMultiWindowMode) return
			show()
			// A cancelled gesture never takes the focus away.
			main.postDelayed({ if (activity.hasWindowFocus()) hide() }, 600)
		}
	}

	@Suppress("DEPRECATION")
	fun register() {
		ContextCompat.registerReceiver(
			activity,
			receiver,
			IntentFilter(Intent.ACTION_CLOSE_SYSTEM_DIALOGS),
			ContextCompat.RECEIVER_NOT_EXPORTED,
		)
	}

	fun unregister() {
		main.removeCallbacksAndMessages(null)
		activity.unregisterReceiver(receiver)
	}

	fun onPause() {
		// Before Android 10 the unfocused half of a split screen is paused.
		if (activity.isInPictureInPictureMode ||
			(Build.VERSION.SDK_INT < Build.VERSION_CODES.Q && activity.isInMultiWindowMode)) return
		// Android 13+ already withholds the stored screenshot.
		if (MainActivity.recentsPreviewMode == RecentsPreviewMode.HIDDEN &&
			Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) return
		show()
	}

	private fun show() {
		val mode = MainActivity.recentsPreviewMode
		if (mode == RecentsPreviewMode.NORMAL || cover != null) return
		val decor = activity.window.decorView as ViewGroup
		val view = ImageView(activity).apply { scaleType = ImageView.ScaleType.FIT_XY }
		val pixels = if (mode == RecentsPreviewMode.BLURRED) copyTinyFrame(decor) else null
		if (pixels == null) {
			val background = TypedValue()
			activity.theme.resolveAttribute(android.R.attr.colorBackground, background, true)
			view.setBackgroundColor(background.data)
		} else {
			view.setImageBitmap(pixels)
			if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
				view.setRenderEffect(RenderEffect.createBlurEffect(40f, 40f, Shader.TileMode.CLAMP))
			}
		}
		cover = view
		decor.addView(view, ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT)
		if (mode == RecentsPreviewMode.BLURRED && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
			// Until this frame is on screen a screenshot would still be clear.
			decor.viewTreeObserver.registerFrameCommitCallback {
				main.post { if (cover === view) activity.setRecentsScreenshotEnabledCompat(true) }
			}
		}
	}

	fun hide() {
		val view = cover ?: return
		cover = null
		(view.parent as? ViewGroup)?.removeView(view)
		activity.applyRecentsScreenshotPolicy()
	}

	/** Flutter's current frame, too small to read. Null if it cannot be copied. */
	private fun copyTinyFrame(root: View): Bitmap? {
		val surface = findSurfaceView(root)?.takeIf { it.holder.surface.isValid && it.width > 0 } ?: return null
		val scale = TINY_SIZE.toFloat() / maxOf(surface.width, surface.height)
		val bitmap = Bitmap.createBitmap(
			(surface.width * scale).toInt().coerceAtLeast(1),
			(surface.height * scale).toInt().coerceAtLeast(1),
			Bitmap.Config.ARGB_8888,
		)
		val thread = HandlerThread("recents-preview").apply { start() }
		return try {
			val done = CountDownLatch(1)
			var copied = false
			PixelCopy.request(surface, bitmap, { result ->
				copied = result == PixelCopy.SUCCESS
				done.countDown()
			}, Handler(thread.looper))
			// Waiting holds back the pause, and with it Android's screenshot.
			bitmap.takeIf { done.await(100, TimeUnit.MILLISECONDS) && copied }
		} catch (error: IllegalArgumentException) {
			Log.w("StashFlow", "Failed to copy the frame for the recents preview", error)
			null
		} finally {
			thread.quitSafely()
		}
	}

	private fun findSurfaceView(view: View): SurfaceView? {
		if (view is SurfaceView) return view
		if (view !is ViewGroup) return null
		for (index in 0 until view.childCount) findSurfaceView(view.getChildAt(index))?.let { return it }
		return null
	}

	private companion object {
		const val TINY_SIZE = 40
		val LEAVING_REASONS = setOf("recentapps", "homekey")
	}
}
