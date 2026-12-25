package io.github.alchemistaloha.stashflow

import android.app.PictureInPictureParams
import android.app.UiModeManager
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.util.Rational
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.provider.Settings
import android.view.KeyEvent
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assert.assertFalse
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows
import org.robolectric.annotation.Config
import org.robolectric.shadows.ShadowLog
import java.io.File
import kotlin.math.roundToInt

@RunWith(RobolectricTestRunner::class)
class MainActivityTest {
    @Test
    @Config(sdk = [33])
    fun `disables recents screenshots on android 13 and newer`() {
        val activity = TestMainActivity()
        activity.applyRecentsScreenshotPolicy()

        assertEquals(false, activity.recentsScreenshotEnabledValue)
    }

    @Test
    @Config(sdk = [33])
    fun `a new activity keeps the chosen recents preview`() {
        MainActivity.recentsPreviewMode = RecentsPreviewMode.NORMAL
        try {
            val activity = TestMainActivity()
            activity.applyRecentsScreenshotPolicy()

            assertEquals(true, activity.recentsScreenshotEnabledValue)
        } finally {
            MainActivity.recentsPreviewMode = RecentsPreviewMode.HIDDEN
        }
    }

    @Test
    @Config(sdk = [32])
    fun `keeps default recents screenshot behavior below android 13`() {
        val activity = TestMainActivity()
        activity.applyRecentsScreenshotPolicy()

        assertNull(activity.recentsScreenshotEnabledValue)
    }

    @Test
    fun `small swipe deltas accumulate into a media volume step`() {
        val activity = Robolectric.buildActivity(MainActivity::class.java).get()
        val audioManager = activity.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val maximum = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
        val initial = maximum / 2
        audioManager.setStreamVolume(AudioManager.STREAM_MUSIC, initial, 0)

        repeat(10) { activity.adjustMediaVolume(0.01) }

        assertEquals(initial + (maximum * 0.1).roundToInt(), audioManager.getStreamVolume(AudioManager.STREAM_MUSIC))
    }

    @Test
    @Config(sdk = [33])
    fun `updates active pip ratio without entering again`() {
        val activity = Robolectric.buildActivity(TestMainActivity::class.java).get()
        activity.enterPictureInPictureMode(PictureInPictureParams.Builder().build())

        assertTrue(activity.updatePipAspectRatio(9, 16))
        assertEquals(Rational(9, 16), activity.lastPipParams?.aspectRatio)
        assertTrue(activity.updatePipAspectRatio(16, 9))
        assertEquals(Rational(16, 9), activity.lastPipParams?.aspectRatio)

        assertFalse(activity.updatePipAspectRatio(1, 0))
        assertFalse(activity.updatePipAspectRatio(-1, 1))
        assertFalse(activity.updatePipAspectRatio(1, 100))
        assertEquals(Rational(16, 9), activity.lastPipParams?.aspectRatio)
        assertTrue(ShadowLog.getLogsForTag("StashFlow").any {
            it.msg == "Failed to update picture-in-picture aspect ratio" &&
                it.throwable is IllegalArgumentException
        })
    }

    @Test
    @Config(sdk = [33])
    fun `does not update pip when the activity is not in pip`() {
        val activity = Robolectric.buildActivity(TestMainActivity::class.java).get()
        assertFalse(activity.updatePipAspectRatio(9, 16))
        assertNull(activity.lastPipParams)
    }

    @Test
    @Config(sdk = [25])
    fun `does not update pip before android 8`() {
        val activity = Robolectric.buildActivity(TestMainActivity::class.java).get()
        assertFalse(activity.updatePipAspectRatio(9, 16))
        assertNull(activity.lastPipParams)
    }

    @Test
    @Config(sdk = [33])
    fun `rejects update apks outside the update cache`() {
        val activity = Robolectric.buildActivity(MainActivity::class.java).get()
        val outside = File(activity.cacheDir, "outside.apk").apply { writeText("apk") }
        val traversal = File(activity.cacheDir, "app_update/../outside.apk")

        assertEquals("failed", activity.installApk(outside))
        assertEquals("failed", activity.installApk(traversal))
    }

    @Test
    @Config(sdk = [33])
    fun `opens install permission settings before the installer`() {
        val activity = Robolectric.buildActivity(MainActivity::class.java).get()
        val apk = File(activity.cacheDir, "app_update/StashFlow-1.0.0.apk").apply {
            parentFile!!.mkdirs()
            writeText("apk")
        }
        val shadowPackageManager = Shadows.shadowOf(activity.packageManager)

        shadowPackageManager.setCanRequestPackageInstalls(false)
        assertEquals("permission_required", activity.installApk(apk))
        assertEquals(
            Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
            Shadows.shadowOf(activity).nextStartedActivity.action,
        )

        shadowPackageManager.setCanRequestPackageInstalls(true)
        assertEquals("started", activity.installApk(apk))
        val installIntent = Shadows.shadowOf(activity).nextStartedActivity
        assertEquals(Intent.ACTION_VIEW, installIntent.action)
        assertEquals("application/vnd.android.package-archive", installIntent.type)
        assertEquals("${activity.packageName}.app_update", installIntent.data?.authority)
    }

    @Test
    fun `detects android tv from leanback feature`() {
        val activity = Robolectric.buildActivity(MainActivity::class.java).get()
        assertFalse(activity.isAndroidTvDevice())

        val shadowPackageManager = Shadows.shadowOf(activity.packageManager)
        shadowPackageManager.setSystemFeature(PackageManager.FEATURE_LEANBACK, true)
        assertTrue(activity.isAndroidTvDevice())

        shadowPackageManager.setSystemFeature(PackageManager.FEATURE_LEANBACK, false)
        assertFalse(activity.isAndroidTvDevice())
    }

    @Test
    @Config(qualifiers = "television")
    fun `detects android tv from television ui mode`() {
        val activity = Robolectric.buildActivity(MainActivity::class.java).get()
        assertTrue(activity.isAndroidTvDevice())
    }

    @Test
    fun `tv back key distinguishes short press from long press`() {
        val activity = Robolectric.buildActivity(TestMainActivity::class.java).get()
        activity.forceAndroidTv = true

        fun press(downTime: Long, action: Int, elapsed: Long, repeat: Int = 0, flags: Int = 0) {
            val event = KeyEvent(downTime, downTime + elapsed, action, KeyEvent.KEYCODE_BACK,
                    repeat, 0, -1, 0, flags)
            assertTrue(activity.dispatchKeyEvent(event))
        }

        press(100, KeyEvent.ACTION_DOWN, 0)
        press(100, KeyEvent.ACTION_UP, 50)
        assertEquals(1, activity.tvShortBackCount)
        assertEquals(0, activity.tvLongBackCount)

        press(1000, KeyEvent.ACTION_DOWN, 0)
        press(1000, KeyEvent.ACTION_DOWN, 600, repeat = 1, flags = KeyEvent.FLAG_LONG_PRESS)
        assertEquals(0, activity.tvLongBackCount)
        press(1000, KeyEvent.ACTION_UP, 750)
        press(1000, KeyEvent.ACTION_UP, 751)
        assertEquals(1, activity.tvLongBackCount)
        assertEquals(1, activity.tvShortBackCount)

        press(2000, KeyEvent.ACTION_DOWN, 0)
        press(2000, KeyEvent.ACTION_UP, 750, flags = KeyEvent.FLAG_CANCELED)
        assertEquals(1, activity.tvLongBackCount)
        assertEquals(1, activity.tvShortBackCount)
    }

    class TestMainActivity : MainActivity() {
        var recentsScreenshotEnabledValue: Boolean? = null
        var lastPipParams: PictureInPictureParams? = null
        var forceAndroidTv: Boolean = false
        var tvShortBackCount: Int = 0
        var tvLongBackCount: Int = 0

        override fun isAndroidTvDevice(): Boolean = forceAndroidTv

        override fun onTvLongBack() {
            tvLongBackCount++
        }

        override fun dispatchTvShortBack() {
            tvShortBackCount++
        }

        override fun setPictureInPictureParams(params: PictureInPictureParams) {
            lastPipParams = params
        }

        override fun setRecentsScreenshotEnabledCompat(enabled: Boolean) {
            recentsScreenshotEnabledValue = enabled
        }
    }
}
