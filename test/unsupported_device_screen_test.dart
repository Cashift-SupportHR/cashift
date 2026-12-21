import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftapp/core/services/security/device_security_service.dart';
import 'package:shiftapp/core/services/security/unsupported_device_screen.dart';
import 'package:shiftapp/l10n/app_localizations_ar.dart';
import 'package:shiftapp/l10n/app_localizations_en.dart';

void main() {
  final arStrings = AppLocalizationsAr();
  final enStrings = AppLocalizationsEn();

  group('UnsupportedDeviceScreen', () {
    testWidgets(
      'displays Arabic developer mode message, icon, and RTL direction',
      (tester) async {
        await tester.pumpWidget(
          const UnsupportedDeviceScreen(
            status: DeviceSecurityStatus.developerModeEnabled,
            locale: Locale('ar'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(arStrings.developer_mode_enabled_title), findsOneWidget);
        expect(find.text(arStrings.developer_mode_enabled_message), findsOneWidget);
        expect(find.text(arStrings.exit_app), findsOneWidget);
        expect(find.byIcon(Icons.developer_mode), findsOneWidget);
        expect(
          Directionality.of(tester.element(find.byType(Scaffold))),
          TextDirection.rtl,
        );
      },
    );

    testWidgets(
      'displays Arabic unsupported device message, icon, and RTL direction',
      (tester) async {
        await tester.pumpWidget(
          const UnsupportedDeviceScreen(
            status: DeviceSecurityStatus.unsupportedDevice,
            locale: Locale('ar'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(arStrings.device_not_supported_title), findsOneWidget);
        expect(find.text(arStrings.device_not_supported_message), findsOneWidget);
        expect(find.text(arStrings.exit_app), findsOneWidget);
        expect(find.byIcon(Icons.security), findsOneWidget);
        expect(
          Directionality.of(tester.element(find.byType(Scaffold))),
          TextDirection.rtl,
        );
      },
    );

    testWidgets(
      'displays English developer mode message, icon, and LTR direction',
      (tester) async {
        await tester.pumpWidget(
          const UnsupportedDeviceScreen(
            status: DeviceSecurityStatus.developerModeEnabled,
            locale: Locale('en'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(enStrings.developer_mode_enabled_title), findsOneWidget);
        expect(find.text(enStrings.developer_mode_enabled_message), findsOneWidget);
        expect(find.text(enStrings.exit_app), findsOneWidget);
        expect(find.byIcon(Icons.developer_mode), findsOneWidget);
        expect(
          Directionality.of(tester.element(find.byType(Scaffold))),
          TextDirection.ltr,
        );
      },
    );

    testWidgets(
      'displays English unsupported device message, icon, and LTR direction',
      (tester) async {
        await tester.pumpWidget(
          const UnsupportedDeviceScreen(
            status: DeviceSecurityStatus.unsupportedDevice,
            locale: Locale('en'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(enStrings.device_not_supported_title), findsOneWidget);
        expect(find.text(enStrings.device_not_supported_message), findsOneWidget);
        expect(find.text(enStrings.exit_app), findsOneWidget);
        expect(find.byIcon(Icons.security), findsOneWidget);
        expect(
          Directionality.of(tester.element(find.byType(Scaffold))),
          TextDirection.ltr,
        );
      },
    );
  });
}
