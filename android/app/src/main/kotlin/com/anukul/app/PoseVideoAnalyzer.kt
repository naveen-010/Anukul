package com.anukul.app

import android.content.Context
import android.graphics.Bitmap
import android.media.MediaMetadataRetriever
import android.os.Build
import android.os.Handler
import android.os.Looper
import com.google.mediapipe.framework.image.BitmapImageBuilder
import com.google.mediapipe.tasks.core.BaseOptions
import com.google.mediapipe.tasks.vision.core.RunningMode
import com.google.mediapipe.tasks.vision.poselandmarker.PoseLandmarker
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.math.max
import kotlin.math.roundToInt

/** Offline video inference. No coaching, anatomy inference or scores in the vision layer. */
class PoseVideoAnalyzer(private val context: Context, messenger: BinaryMessenger) {
    private val methods = MethodChannel(messenger, "anukul/pose")
    private val events = EventChannel(messenger, "anukul/pose_progress")
    private val main = Handler(Looper.getMainLooper())
    private val executor = Executors.newSingleThreadExecutor()
    private val busy = AtomicBoolean(false)
    private val cancelled = AtomicBoolean(false)
    private var sink: EventChannel.EventSink? = null

    init {
        events.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, eventSink: EventChannel.EventSink) { sink = eventSink }
            override fun onCancel(arguments: Any?) { sink = null }
        })
        methods.setMethodCallHandler { call, reply ->
            when (call.method) {
                "cancel" -> { cancelled.set(true); reply.success(null) }
                "analyze" -> {
                    val path = call.argument<String>("path")
                    if (path.isNullOrBlank()) reply.error("video", "Choose a video first.", null)
                    else if (!busy.compareAndSet(false, true)) reply.error("busy", "Analysis is still stopping. Try again.", null)
                    else {
                        cancelled.set(false)
                        executor.execute {
                            try {
                                val result = analyze(path)
                                main.post { reply.success(result) }
                            } catch (e: Exception) {
                                main.post { reply.error(if (cancelled.get()) "cancelled" else "analysis", e.message ?: "Could not read this video.", null) }
                            } finally { busy.set(false) }
                        }
                    }
                }
                else -> reply.notImplemented()
            }
        }
    }

    private fun analyze(path: String): Map<String, Any> {
        val retriever = MediaMetadataRetriever()
        var landmarker: PoseLandmarker? = null
        try {
            retriever.setDataSource(path)
            val duration = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull() ?: 0L
            require(duration in 5000..25000) { "Choose a 5–25 second clip. Trim longer videos in your gallery first." }
            val options = PoseLandmarker.PoseLandmarkerOptions.builder()
                .setBaseOptions(BaseOptions.builder().setModelAssetPath("pose_landmarker_lite.task").build())
                .setRunningMode(RunningMode.VIDEO)
                .setNumPoses(2)
                .setMinPoseDetectionConfidence(0.5f)
                .setMinPosePresenceConfidence(0.5f)
                .setMinTrackingConfidence(0.5f)
                .build()
            landmarker = PoseLandmarker.createFromOptions(context, options)
            val frames = ArrayList<Map<String, Any>>()
            var width = 0
            var height = 0
            // Ten samples/second limits memory and makes offline CPU processing practical.
            for (time in 0L until duration step 100L) {
                check(!cancelled.get()) { "Analysis cancelled." }
                val decoded = if (Build.VERSION.SDK_INT >= 27) {
                    retriever.getScaledFrameAtTime(time * 1000, MediaMetadataRetriever.OPTION_CLOSEST, 640, 640)
                } else retriever.getFrameAtTime(time * 1000, MediaMetadataRetriever.OPTION_CLOSEST)
                if (decoded == null) {
                    frames.add(mapOf("ms" to time, "people" to 0, "points" to emptyList<Any>()))
                    continue
                }
                val scale = 640.0 / max(decoded.width, decoded.height)
                val scaled = if (scale < 1) Bitmap.createScaledBitmap(decoded, (decoded.width * scale).roundToInt(), (decoded.height * scale).roundToInt(), true) else decoded
                val bitmap = if (scaled.config == Bitmap.Config.ARGB_8888) scaled else scaled.copy(Bitmap.Config.ARGB_8888, false)
                width = bitmap.width
                height = bitmap.height
                val image = BitmapImageBuilder(bitmap).build()
                try {
                    val detection = landmarker.detectForVideo(image, time)
                    val poses = detection.landmarks()
                    // Multiple people is ambiguous: never silently switch to a different athlete.
                    val points = if (poses.size == 1) poses[0].map { p ->
                        listOf(p.x().toDouble(), p.y().toDouble(), p.visibility().orElse(0f).toDouble(), p.presence().orElse(0f).toDouble())
                    } else emptyList()
                    frames.add(mapOf("ms" to time, "people" to poses.size, "points" to points))
                } finally {
                    image.close()
                    if (bitmap !== scaled) bitmap.recycle()
                    if (scaled !== decoded) scaled.recycle()
                    decoded.recycle()
                }
                val progress = (time + 100).toDouble() / duration
                main.post { sink?.success(progress.coerceAtMost(1.0)) }
            }
            return mapOf("durationMs" to duration, "width" to width, "height" to height, "frames" to frames, "model" to "MediaPipe Pose Landmarker Lite / float16 v1")
        } finally {
            landmarker?.close()
            retriever.release()
        }
    }

    fun close() {
        cancelled.set(true)
        methods.setMethodCallHandler(null)
        events.setStreamHandler(null)
        sink = null
        executor.shutdown()
    }
}
