import 'dart:io';
import 'package:flutter/foundation.dart';

/// Platform helpers distinguishing desktop targets (Windows, macOS, Linux)
/// from mobile/web without throwing on web.
class PlatformUtils {
  const PlatformUtils._();

  static bool get isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  static bool get isWindows => !kIsWeb && Platform.isWindows;

  static bool get isMacOS => !kIsWeb && Platform.isMacOS;

  static bool get isLinux => !kIsWeb && Platform.isLinux;

  static bool get isAndroid => !kIsWeb && Platform.isAndroid;

  static bool get isIOS => !kIsWeb && Platform.isIOS;
}
