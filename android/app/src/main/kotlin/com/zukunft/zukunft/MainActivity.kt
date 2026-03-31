package com.zukunft.zukunft

import com.zukunft.zukunft.pty.PtyPlugin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    PtyPlugin.registerWith(flutterEngine)
  }
}
