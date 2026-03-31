package com.zukunft.zukunft.pty

import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ConcurrentHashMap

class PtyPlugin : MethodChannel.MethodCallHandler {
  private val processes = ConcurrentHashMap<Int, PtyProcess>()
  private var nextId = 1
  private var eventSink: EventChannel.EventSink? = null
  private val mainHandler = Handler(Looper.getMainLooper())

  companion object {
    private const val METHOD_CHANNEL = "com.zukunft.app/pty"
    private const val EVENT_CHANNEL = "com.zukunft.app/pty/output"

    fun registerWith(flutterEngine: FlutterEngine) {
      val plugin = PtyPlugin()

      val methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
      methodChannel.setMethodCallHandler(plugin)

      val eventChannel = EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
      eventChannel.setStreamHandler(
              object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                  plugin.eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                  plugin.eventSink = null
                }
              }
      )
    }
  }

  override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
    when (call.method) {
      "create" -> {
        try {
          val rows = call.argument<Int>("rows") ?: 24
          val columns = call.argument<Int>("columns") ?: 80
          val command = call.argument<String>("command") ?: "/system/bin/sh"
          @Suppress("UNCHECKED_CAST")
          val environment = call.argument<Map<String, String>>("environment") ?: emptyMap()

          val id = nextId++
          val process = PtyProcess(id, command, rows, columns, environment)

          process.setOutputCallback { data ->
            mainHandler.post { eventSink?.success(data.toList()) }
          }

          process.setExitCallback { exitCode ->
            mainHandler.post {
              eventSink?.success(mapOf("type" to "exit", "id" to id, "exitCode" to exitCode))
            }
            processes.remove(id)
          }

          process.start()
          processes[id] = process
          result.success(id)
        } catch (e: Exception) {
          result.error("PTY_CREATE_ERROR", e.message, null)
        }
      }
      "write" -> {
        val id = call.argument<Int>("id")
        @Suppress("UNCHECKED_CAST") val data = call.argument<ByteArray>("data")
        if (id != null && data != null) {
          processes[id]?.write(data)
          result.success(null)
        } else {
          result.error("INVALID_ARGS", "Missing id or data", null)
        }
      }
      "resize" -> {
        val id = call.argument<Int>("id")
        val rows = call.argument<Int>("rows")
        val columns = call.argument<Int>("columns")
        if (id != null && rows != null && columns != null) {
          processes[id]?.resize(rows, columns)
          result.success(null)
        } else {
          result.error("INVALID_ARGS", "Missing arguments", null)
        }
      }
      "close" -> {
        val id = call.argument<Int>("id")
        if (id != null) {
          processes[id]?.close()
          processes.remove(id)
          result.success(null)
        } else {
          result.error("INVALID_ARGS", "Missing id", null)
        }
      }
      else -> result.notImplemented()
    }
  }
}
