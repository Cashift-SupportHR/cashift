import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:protect_app/protect_app.dart';
import 'package:jailbreak_root_detection/jailbreak_root_detection.dart';
import 'package:root_checker_plus/root_checker_plus.dart';

enum DeviceSecurityStatus {
  secure,
  developerModeEnabled,
  unsupportedDevice,
}

class DeviceSecurityService {
  /// Returns a [DeviceSecurityStatus] describing whether the device passes every
  /// platform-appropriate check, has Developer Mode enabled, or is unsupported.
  static Future<DeviceSecurityStatus> checkDeviceSecurity() async {
    if (Platform.isAndroid) {
      // 1️⃣ Only allow release builds
      if (!kReleaseMode) return DeviceSecurityStatus.unsupportedDevice;

      // 2️⃣ Android-only checks
      final protector = ProtectApp();

      // 3a. Emulator / Simulator
      final isRealDevice = await protector.isItRealDevice() ?? false;
      if (!isRealDevice) return DeviceSecurityStatus.unsupportedDevice;

      // 2b. Root detection
      final rooted = await RootCheckerPlus.isRootChecker() ?? true;
      if (rooted) return DeviceSecurityStatus.unsupportedDevice;

      // 2a. Developer Options OFF (checked after emulator & root so this status
      // is only returned when disabling Developer Options will unblock the user)
      final devMode = await RootCheckerPlus.isDeveloperMode() ?? true;
      if (devMode) return DeviceSecurityStatus.developerModeEnabled;
    }

    // 4️⃣ iOS-only checks
    if (Platform.isIOS) {
      // 4a. Jailbreak detection
      final jailbroken = await RootCheckerPlus.isJailbreak() ?? true;
      if (jailbroken) return DeviceSecurityStatus.unsupportedDevice;

      // 4b. Tamper (bundle-ID repackaging)
      final tampered = await JailbreakRootDetection.instance.isNotTrust;
      if (tampered) return DeviceSecurityStatus.unsupportedDevice;
    }

    // If we get here, every platform check passed
    return DeviceSecurityStatus.secure;
  }

  /// Returns true only if the device passes every platform-appropriate check.
  static Future<bool> isDeviceSecure() async {
    return (await checkDeviceSecurity()) == DeviceSecurityStatus.secure;
  }
}
