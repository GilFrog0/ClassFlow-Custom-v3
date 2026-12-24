package com.classflow.classflow.widget

import android.app.Activity
import android.graphics.Color
import android.graphics.drawable.ColorDrawable
import android.media.MediaPlayer
import android.net.Uri
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup
import android.widget.FrameLayout
import android.widget.MediaController
import android.widget.Toast
import android.widget.VideoView

class VideoPlayerActivity : Activity() {
    private var videoView: VideoView? = null
    private var mediaPlayer: MediaPlayer? = null
    private var muted = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.setBackgroundDrawable(ColorDrawable(Color.parseColor("#CC05070D")))

        val rawUri = intent?.getStringExtra("mediaUri")
        if (rawUri.isNullOrBlank()) {
            finish()
            return
        }

        val root = FrameLayout(this).apply {
            setOnClickListener { finish() }
        }

        val vv = VideoView(this).apply {
            setVideoURI(Uri.parse(rawUri))
            val controller = MediaController(this@VideoPlayerActivity)
            controller.setAnchorView(this)
            setMediaController(controller)
            setOnPreparedListener { mp ->
                mediaPlayer = mp
                mp.isLooping = true
                start()
            }
            setOnErrorListener { _, _, _ ->
                Toast.makeText(
                    this@VideoPlayerActivity,
                    "Не удалось воспроизвести видео",
                    Toast.LENGTH_SHORT
                ).show()
                finish()
                true
            }
            setOnClickListener {
                muted = !muted
                val vol = if (muted) 0f else 1f
                mediaPlayer?.setVolume(vol, vol)
            }
        }
        videoView = vv

        root.addView(vv, FrameLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.WRAP_CONTENT,
            Gravity.CENTER
        ))

        setContentView(root)
    }

    override fun onPause() {
        super.onPause()
        videoView?.pause()
    }

    override fun onDestroy() {
        videoView?.stopPlayback()
        videoView = null
        mediaPlayer = null
        super.onDestroy()
    }
}
