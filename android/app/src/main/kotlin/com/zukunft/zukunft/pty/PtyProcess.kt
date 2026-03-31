package com.zukunft.zukunft.pty

import android.util.Log

class PtyProcess(
        private val id: Int,
        private val command: String,
        private var rows: Int,
        private var columns: Int,
        private val environment: Map<String, String>
) {
  companion object {
    private const val TAG = "PtyProcess"

    init {
      System.loadLibrary("native_pty")
    }
  }

  // Native methods
  private external fun nativeCreatePty(
          command: String,
          rows: Int,
          columns: Int,
          envVars: Array<String>
  ): IntArray

  private external fun nativeWritePty(fd: Int, data: ByteArray, length: Int)
  private external fun nativeResizePty(fd: Int, rows: Int, columns: Int)
  private external fun nativeClosePty(fd: Int)
  private external fun nativeWaitFor(pid: Int): Int
  private external fun nativeReadPty(fd: Int): ByteArray?
  private external fun nativeReadPtyWithTimeout(fd: Int, timeoutMs: Int): ByteArray?
  private external fun nativePollFor(pid: Int): Int

  private var masterFd: Int = -1
  private var pid: Int = -1
  private var outputCallback: ((ByteArray) -> Unit)? = null
  private var exitCallback: ((Int) -> Unit)? = null
  private var running = false

  fun setOutputCallback(callback: (ByteArray) -> Unit) {
    outputCallback = callback
  }

  fun setExitCallback(callback: (Int) -> Unit) {
    exitCallback = callback
  }

  fun start() {
    try {
      Log.d(TAG, "Starting shell with PTY: $command, rows=$rows, cols=$columns")

      // Convert environment map to array
      val envArray = environment.map { "${it.key}=${it.value}" }.toTypedArray()

      // Create PTY using native method
      val result = nativeCreatePty(command, rows, columns, envArray)
      masterFd = result[0]
      pid = result[1]

      Log.d(TAG, "PTY created: masterFd=$masterFd, pid=$pid")

      if (masterFd < 0 || pid < 0) {
        throw Exception("Failed to create PTY")
      }

      running = true

      // Start reading output in a background thread
      Thread {
                try {
                  while (running) {
                    // Read with timeout using poll
                    val data = nativeReadPtyWithTimeout(masterFd, 50) // 50ms timeout
                    if (data != null && data.isNotEmpty()) {
                      Log.d(TAG, "Output: ${String(data, Charsets.UTF_8)}")
                      outputCallback?.invoke(data)
                    }
                    // Check if process exited (non-blocking)
                    val exitCode = nativePollFor(pid)
                    if (exitCode >= 0) {
                      Log.d(TAG, "Process exited with code: $exitCode")
                      exitCallback?.invoke(exitCode)
                      break
                    }
                  }
                } catch (e: Exception) {
                  Log.e(TAG, "Read error: ${e.message}", e)
                } finally {
                  running = false
                }
              }
              .start()

      // Send initial prompt
      outputCallback?.invoke("\r\n".toByteArray())
    } catch (e: Exception) {
      Log.e(TAG, "Failed to start shell: ${e.message}", e)
      outputCallback?.invoke("Failed to start shell: ${e.message}\r\n".toByteArray())
      exitCallback?.invoke(-1)
    }
  }

  fun write(data: ByteArray) {
    try {
      val str = String(data, Charsets.UTF_8)
      Log.d(TAG, "Writing: $str")
      nativeWritePty(masterFd, data, data.size)
    } catch (e: Exception) {
      Log.e(TAG, "Write error: ${e.message}", e)
    }
  }

  fun resize(newRows: Int, newColumns: Int) {
    rows = newRows
    columns = newColumns
    if (masterFd >= 0) {
      try {
        nativeResizePty(masterFd, rows, columns)
        Log.d(TAG, "Resized to $rows x $columns")
      } catch (e: Exception) {
        Log.e(TAG, "Resize error: ${e.message}", e)
      }
    }
  }

  fun close() {
    running = false
    try {
      if (masterFd >= 0) {
        nativeClosePty(masterFd)
        masterFd = -1
      }
      if (pid >= 0) {
        nativeWaitFor(pid)
        pid = -1
      }
    } catch (e: Exception) {
      Log.e(TAG, "Close error: ${e.message}", e)
    }
  }
}
