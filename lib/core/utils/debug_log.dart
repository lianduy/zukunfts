import 'package:flutter/foundation.dart';

/// 统一的调试日志工具类
///
/// 仅在 debug 模式下输出日志，release 模式下自动禁用
class DebugLog {
  /// 输出调试日志
  static void log(String message, {String? tag}) {
    if (kDebugMode) {
      final prefix = tag != null ? '[$tag] $message' : message;
      print(prefix);
    }
  }

  /// 输出错误日志
  static void error(dynamic error, {String? tag, StackTrace? stackTrace}) {
    if (kDebugMode) {
      final prefix = tag != null ? '[$tag]' : '';
      print('$prefix Error: $error');
      if (stackTrace != null) {
        print('$prefix Stack trace: $stackTrace');
      }
    }
  }

  /// 输出带标签的调试日志
  static void debug(String tag, String message) {
    if (kDebugMode) {
      print('[$tag] $message');
    }
  }
}
