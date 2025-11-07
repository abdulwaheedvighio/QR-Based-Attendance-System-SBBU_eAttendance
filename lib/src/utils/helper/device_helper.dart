import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A utility class for handling device-related helpers like
/// screen size, keyboard, orientation, and system UI settings.
class UDeviceHelper {
  UDeviceHelper._(); // Private constructor (no instance allowed)

  /// Hide keyboard if open
  static void hideKeyboard(BuildContext context) {
    FocusScope.of(context).unfocus();
  }

  /// Change status bar color
  static Future<void> setStatusBarColor(Color color,
      {Brightness iconBrightness = Brightness.light}) async {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: color,
        statusBarIconBrightness: iconBrightness,
      ),
    );
  }

  /// Check if device is in landscape orientation
  static bool isLandscapeOrientation(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  /// Check if device is in portrait orientation
  static bool isPortraitOrientation(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.portrait;
  }

  /// Enable or disable fullscreen mode
  static void setFullScreen(bool enable) {
    SystemChrome.setEnabledSystemUIMode(
      enable ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
  }

  /// Get default BottomNavigationBar height
  static double getBottomNavigationBarHeight() {
    return kBottomNavigationBarHeight;
  }

  /// Get screen height
  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  /// Get screen width
  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  /// Get default AppBar height
  static double getAppBarHeight() {
    return kToolbarHeight;
  }

  /// Get keyboard height (when opened)
  static double getKeyboardHeight(BuildContext context) {
    return MediaQuery.of(context).viewInsets.bottom;
  }
}
