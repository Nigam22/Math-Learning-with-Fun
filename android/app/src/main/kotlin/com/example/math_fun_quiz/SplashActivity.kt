package com.example.math_fun_quiz

import android.animation.ObjectAnimator
import android.animation.AnimatorSet
import android.app.Activity
import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.animation.BounceInterpolator
import android.view.animation.LinearInterpolator
import android.view.animation.AccelerateDecelerateInterpolator
import android.widget.ProgressBar
import android.widget.ImageView
import android.widget.TextView

class SplashActivity : Activity() {
    
    private lateinit var progressBar: ProgressBar
    private lateinit var appIcon: ImageView
    private lateinit var appTitle: TextView
    private lateinit var appSubtitle: TextView
    private val splashDuration: Long = 800 // Fast launch for better UX
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.splash_screen)
        
        // Find views
        progressBar = findViewById(R.id.loading_progress)
        appIcon = findViewById(R.id.app_icon)
        appTitle = findViewById(R.id.app_title)
        appSubtitle = findViewById(R.id.app_subtitle)
        
        // Start fun animations for kids!
        startKidFriendlyAnimations()
        
        // Animate the progress bar from 0 to 100 (left to right)
        val progressAnimator = ObjectAnimator.ofInt(progressBar, "progress", 0, 100)
        progressAnimator.duration = splashDuration
        progressAnimator.interpolator = AccelerateDecelerateInterpolator()
        progressAnimator.start()
        
        // Navigate to MainActivity after splash duration
        Handler(Looper.getMainLooper()).postDelayed({
            startActivity(Intent(this, MainActivity::class.java))
            finish()
            // Smooth transition
            overridePendingTransition(android.R.anim.fade_in, android.R.anim.fade_out)
        }, splashDuration)
    }
    
    private fun startKidFriendlyAnimations() {
        // 1. Bounce animation for app icon (fun for kids!)
        val iconBounce = ObjectAnimator.ofFloat(appIcon, "translationY", -50f, 0f)
        iconBounce.duration = 600
        iconBounce.interpolator = BounceInterpolator()
        
        val iconScale = ObjectAnimator.ofFloat(appIcon, "scaleX", 0.7f, 1f)
        iconScale.duration = 600
        
        val iconScaleY = ObjectAnimator.ofFloat(appIcon, "scaleY", 0.7f, 1f)
        iconScaleY.duration = 600
        
        // 2. Fade in title (appears magically)
        val titleFade = ObjectAnimator.ofFloat(appTitle, "alpha", 0f, 1f)
        titleFade.duration = 500
        titleFade.startDelay = 200
        
        // 3. Slide in subtitle from bottom
        val subtitleSlide = ObjectAnimator.ofFloat(appSubtitle, "translationY", 50f, 0f)
        subtitleSlide.duration = 500
        subtitleSlide.startDelay = 300
        
        val subtitleFade = ObjectAnimator.ofFloat(appSubtitle, "alpha", 0f, 1f)
        subtitleFade.duration = 500
        subtitleFade.startDelay = 300
        
        // Play all animations together
        val animatorSet = AnimatorSet()
        animatorSet.playTogether(iconBounce, iconScale, iconScaleY, titleFade, subtitleSlide, subtitleFade)
        animatorSet.start()
    }
}
