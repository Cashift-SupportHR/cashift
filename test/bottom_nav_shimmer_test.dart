import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shiftapp/l10n/app_localizations.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/home_shell_shimmer.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/map_shimmer.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/overview_shimmer.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/profile_shimmer.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/services_shimmer.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/wallet_shimmer.dart';

void main() {
  Future<void> pumpShimmer(
    WidgetTester tester,
    Widget Function() builder,
    Locale locale,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      GetMaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const Scaffold(body: SizedBox.shrink()),
      ),
    );
    await tester.pump();

    await tester.pumpWidget(
      GetMaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: builder()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
  }

  final shimmers = <String, Widget Function()>{
    'OverviewShimmer': () => OverviewShimmer(),
    'MapShimmer': () => MapShimmer(),
    'ServicesShimmer': () => ServicesShimmer(),
    'WalletShimmer': () => WalletShimmer(),
    'ProfileShimmer': () => ProfileShimmer(),
    'HomeShellShimmer': () => HomeShellShimmer(),
  };

  for (final entry in shimmers.entries) {
    testWidgets('${entry.key} renders cleanly in Arabic (RTL)', (tester) async {
      await pumpShimmer(tester, entry.value, const Locale('ar'));
    });

    testWidgets('${entry.key} renders cleanly in English (LTR)',
        (tester) async {
      await pumpShimmer(tester, entry.value, const Locale('en'));
    });
  }
}
