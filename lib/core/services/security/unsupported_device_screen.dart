// lib/unsupported_device_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shiftapp/core/services/material_app_config.dart';
import 'package:shiftapp/core/services/security/device_security_service.dart';
import 'package:shiftapp/l10n/app_localizations.dart';

class UnsupportedDeviceScreen extends StatelessWidget {
  final DeviceSecurityStatus status;
  final Locale locale;

  const UnsupportedDeviceScreen({
    Key? key,
    this.status = DeviceSecurityStatus.unsupportedDevice,
    this.locale = const Locale('ar'),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDeveloperMode = status == DeviceSecurityStatus.developerModeEnabled;
    print('isDeveloperMode ${status} ');

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: MaterialAppConfig().theme,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (innerContext) {
          final strings = AppLocalizations.of(innerContext)!;
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isDeveloperMode ? Icons.developer_mode : Icons.security,
                      size: 100,
                      color: isDeveloperMode ? Colors.orange : Colors.redAccent,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      isDeveloperMode
                          ? strings.developer_mode_enabled_title
                          : strings.device_not_supported_title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isDeveloperMode
                          ? strings.developer_mode_enabled_message
                          : strings.device_not_supported_message,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: () => SystemNavigator.pop(),
                      child: Text(strings.exit_app),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
