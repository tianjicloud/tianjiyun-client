package com.follow.clash

import android.animation.Animator
import android.animation.AnimatorListenerAdapter
import android.animation.AnimatorSet
import android.animation.ObjectAnimator
import android.animation.ValueAnimator
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.View
import android.view.animation.PathInterpolator
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import androidx.core.splashscreen.SplashScreenViewProvider
import com.follow.clash.plugins.AppPlugin
import com.follow.clash.plugins.BatteryPlugin
import com.follow.clash.plugins.DeviceKeyPlugin
import com.follow.clash.plugins.ServicePlugin
import com.follow.clash.plugins.TilePlugin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var appPlugin: AppPlugin? = null
    private var isFlutterUiReady = false
    private val mainHandler = Handler(Looper.getMainLooper())
    private val splashFailsafe = Runnable { isFlutterUiReady = true }

    override fun onCreate(savedInstanceState: Bundle?) {
        val splashScreen = installSplashScreen()
        super.onCreate(savedInstanceState)
        splashScreen.setKeepOnScreenCondition { !isFlutterUiReady }
        mainHandler.postDelayed(splashFailsafe, SPLASH_FAILSAFE_MS)
        splashScreen.setOnExitAnimationListener(::playSplashExitAnimation)
    }

    override fun onFlutterUiDisplayed() {
        super.onFlutterUiDisplayed()
        isFlutterUiReady = true
        mainHandler.removeCallbacks(splashFailsafe)
    }

    private fun playSplashExitAnimation(provider: SplashScreenViewProvider) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !ValueAnimator.areAnimatorsEnabled()) {
            provider.remove()
            return
        }
        val interpolator = PathInterpolator(0.2f, 0f, 0f, 1f)
        val animators = mutableListOf<Animator>()
        // Some OEM Android 12 ROMs throw when the system splash has no icon view.
        val iconView = runCatching { provider.iconView }.getOrNull()
        if (iconView != null) {
            animators += ObjectAnimator.ofFloat(iconView, View.SCALE_X, 1f, 1.12f).apply {
                duration = ICON_EXIT_DURATION_MS
                this.interpolator = interpolator
            }
            animators += ObjectAnimator.ofFloat(iconView, View.SCALE_Y, 1f, 1.12f).apply {
                duration = ICON_EXIT_DURATION_MS
                this.interpolator = interpolator
            }
            animators += ObjectAnimator.ofFloat(iconView, View.ALPHA, 1f, 0f).apply {
                duration = ICON_EXIT_DURATION_MS
                this.interpolator = interpolator
            }
        }
        animators += ObjectAnimator.ofFloat(provider.view, View.ALPHA, 1f, 0f).apply {
            startDelay = VEIL_EXIT_DELAY_MS
            duration = VEIL_EXIT_DURATION_MS
            this.interpolator = interpolator
        }
        AnimatorSet().apply {
            playTogether(animators)
            addListener(object : AnimatorListenerAdapter() {
                private var removed = false

                private fun removeOnce() {
                    if (!removed) {
                        removed = true
                        provider.remove()
                    }
                }

                override fun onAnimationEnd(animation: Animator) = removeOnce()

                override fun onAnimationCancel(animation: Animator) = removeOnce()
            })
            start()
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        appPlugin = AppPlugin().also(flutterEngine.plugins::add)
        flutterEngine.plugins.add(BatteryPlugin())
        flutterEngine.plugins.add(DeviceKeyPlugin())
        flutterEngine.plugins.add(ServicePlugin())
        flutterEngine.plugins.add(TilePlugin())
        ServiceState.attachFlutterEngine(flutterEngine)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        appPlugin?.onRouteIntent(intent)
    }

    override fun onDestroy() {
        mainHandler.removeCallbacks(splashFailsafe)
        flutterEngine?.let(ServiceState::detachFlutterEngine)
        super.onDestroy()
    }

    private companion object {
        const val SPLASH_FAILSAFE_MS = 3000L
        const val ICON_EXIT_DURATION_MS = 220L
        const val VEIL_EXIT_DELAY_MS = 40L
        const val VEIL_EXIT_DURATION_MS = 260L
    }
}
