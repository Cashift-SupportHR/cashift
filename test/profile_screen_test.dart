import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shiftapp/core/services/material_app_config.dart';
import 'package:shiftapp/domain/entities/account/app_feature.dart';
import 'package:shiftapp/domain/entities/account/user.dart';
import 'package:shiftapp/l10n/app_localizations.dart';
import 'package:shiftapp/l10n/app_localizations_ar.dart';
import 'package:shiftapp/l10n/app_localizations_en.dart';
import 'package:shiftapp/presentation/presentationUser/common/common_state.dart';
import 'package:shiftapp/presentation/presentationUser/profile/view/bloc/profile_ui_state.dart';
import 'package:shiftapp/presentation/presentationUser/profile/view/pages/profile_screen.dart';
import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:sizer/sizer.dart';

Future<void> _loadFontIfExists(String family, String path) async {
  final file = File(path);
  if (!file.existsSync()) return;
  final bytes = file.readAsBytesSync();
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.view(bytes.buffer)));
  await loader.load();
}

String? _findMaterialIconsFont() {
  final execFile = File(Platform.resolvedExecutable);
  // Typical path: <flutter>/bin/cache/artifacts/engine/windows-x64/flutter_tester.exe
  // or <flutter>/bin/cache/dart-sdk/bin/dart.exe
  Directory dir = execFile.parent;
  for (var i = 0; i < 6; i++) {
    final candidate = File(
      '${dir.path}${Platform.pathSeparator}artifacts${Platform.pathSeparator}material_fonts${Platform.pathSeparator}MaterialIcons-Regular.otf',
    );
    if (candidate.existsSync()) return candidate.path;
    final candidateBin = File(
      '${dir.path}${Platform.pathSeparator}bin${Platform.pathSeparator}cache${Platform.pathSeparator}artifacts${Platform.pathSeparator}material_fonts${Platform.pathSeparator}MaterialIcons-Regular.otf',
    );
    if (candidateBin.existsSync()) return candidateBin.path;
    dir = dir.parent;
  }
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    final envCandidate = File(
      '$flutterRoot${Platform.pathSeparator}bin${Platform.pathSeparator}cache${Platform.pathSeparator}artifacts${Platform.pathSeparator}material_fonts${Platform.pathSeparator}MaterialIcons-Regular.otf',
    );
    if (envCandidate.existsSync()) return envCandidate.path;
  }
  return null;
}

Future<void> _loadAppFonts() async {
  await _loadFontIfExists('Regular', 'fonts/alfont_com_Somar-Regular.otf');
  await _loadFontIfExists('Medium', 'fonts/alfont_com_Somar-Medium.otf');
  await _loadFontIfExists('Bold', 'fonts/alfont_com_Somar-Bold.otf');
  await _loadFontIfExists('SemiBold', 'fonts/Somar-SemiBold.otf');
  await _loadFontIfExists('Light', 'fonts/alfont_com_Somar-Light.otf');
  final materialIconsPath = _findMaterialIconsFont();
  if (materialIconsPath != null) {
    await _loadFontIfExists('MaterialIcons', materialIconsPath);
  }
}

ProfileInitialize _buildSampleProfile({required String name}) {
  return ProfileInitialize(
    user: User(
      id: 101,
      name: name,
      phone: '+966 55 123 4567',
      isCompeleteProfile: true,
      profileImagePath: null,
    ),
    accountServices: AppFeature(
      bankAccountEnable: true,
      isAllowFaceRecognition: false,
      rateEnable: true,
      adminEnable: false,
    ),
  );
}

class _DelayedChildHost extends StatefulWidget {
  final Widget Function(BuildContext context) builder;

  const _DelayedChildHost({required this.builder});

  @override
  State<_DelayedChildHost> createState() => _DelayedChildHostState();
}

class _DelayedChildHostState extends State<_DelayedChildHost> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _ready = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const SizedBox.shrink();
    }
    return widget.builder(context);
  }
}

Widget _buildTestApp({
  required Locale locale,
  required ProfileInitialize profileData,
  required Function(ProfileUiState state) onUpdateState,
  GlobalKey? boundaryKey,
}) {
  return Sizer(
    builder: (context, orientation, deviceType) {
      return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: MaterialAppConfig().theme,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: _DelayedChildHost(
          builder: (context) {
            final scaffold = Scaffold(
              backgroundColor: kBackground,
              body: ProfileScreen(
                user: profileData,
                onUpdateState: onUpdateState,
              ),
            );
            if (boundaryKey != null) {
              return RepaintBoundary(key: boundaryKey, child: scaffold);
            }
            return scaffold;
          },
        ),
      );
    },
  );
}

Future<void> _maybeCaptureScreenshot({
  required WidgetTester tester,
  required GlobalKey boundaryKey,
  required String fileName,
}) async {
  final outDir = Platform.environment['PROFILE_SCREENSHOT_DIR'];
  if (outDir == null || outDir.isEmpty) return;

  final ctx = boundaryKey.currentContext!;
  await tester.runAsync(() async {
    await precacheImage(const AssetImage('images/attachment_emp.png'), ctx);
  });
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    final boundary =
        boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final ui.Image image = await boundary.toImage(pixelRatio: 2.0);
    final ByteData? byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (byteData != null) {
      final outFile = File('$outDir${Platform.pathSeparator}$fileName');
      outFile.parent.createSync(recursive: true);
      outFile.writeAsBytesSync(byteData.buffer.asUint8List());
    }
  });
}

void main() {
  final arStrings = AppLocalizationsAr();
  final enStrings = AppLocalizationsEn();

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadAppFonts();
  });

  group('ProfileScreen Redesign', () {
    testWidgets(
      'renders all sections cleanly in Arabic (RTL) without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(390 * 2, 1340 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final boundaryKey = GlobalKey();
        final emitted = <ProfileUiState>[];

        await tester.pumpWidget(
          _buildTestApp(
            locale: const Locale('ar'),
            profileData: _buildSampleProfile(name: 'أحمد محمد العتيبي'),
            onUpdateState: emitted.add,
            boundaryKey: boundaryKey,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('أحمد محمد العتيبي'), findsOneWidget);
        expect(find.text('+966 55 123 4567'), findsOneWidget);
        expect(find.text(arStrings.profile_complete_badge), findsOneWidget);
        expect(find.text(arStrings.profile_personal_section), findsOneWidget);
        expect(find.text(arStrings.profile_work_section), findsOneWidget);
        expect(find.text(arStrings.resume), findsOneWidget);
        expect(find.text(arStrings.working_hours), findsOneWidget);
        expect(find.text(arStrings.requests), findsOneWidget);
        expect(find.text(arStrings.activity_log_title), findsOneWidget);
        expect(find.text(arStrings.add_face_print), findsOneWidget);
        expect(find.text(arStrings.favorite_places), findsOneWidget);
        expect(find.text(arStrings.attachments), findsOneWidget);
        expect(find.text(arStrings.request_our_services), findsOneWidget);
        expect(
          find.text(arStrings.request_our_services_for_companies),
          findsOneWidget,
        );
        expect(find.text(arStrings.general_settings), findsOneWidget);
        expect(
          tester.getTopLeft(find.text(arStrings.general_settings)).dy,
          lessThan(
            tester.getTopLeft(find.text(arStrings.request_our_services)).dy,
          ),
        );
        expect(find.text(arStrings.whatsapp), findsNothing);
        expect(find.text(arStrings.call_us), findsNothing);
        expect(find.text('support@cashift.com.sa'), findsNothing);
        expect(find.text('cashift.com.sa'), findsNothing);
        expect(find.text(arStrings.change_language_label), findsOneWidget);
        expect(find.text(arStrings.logout), findsOneWidget);
        expect(find.text(arStrings.delete_account), findsOneWidget);
        expect(
          Directionality.of(tester.element(find.byType(Scaffold))),
          TextDirection.rtl,
        );
        expect(tester.takeException(), isNull);

        await _maybeCaptureScreenshot(
          tester: tester,
          boundaryKey: boundaryKey,
          fileName: 'profile_screen_ar.png',
        );
      },
    );

    testWidgets(
      'renders all sections cleanly in English (LTR) without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(390 * 2, 1340 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final boundaryKey = GlobalKey();
        final emitted = <ProfileUiState>[];

        await tester.pumpWidget(
          _buildTestApp(
            locale: const Locale('en'),
            profileData: _buildSampleProfile(name: 'Ahmed Mohammed'),
            onUpdateState: emitted.add,
            boundaryKey: boundaryKey,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Ahmed Mohammed'), findsOneWidget);
        expect(find.text(enStrings.profile_complete_badge), findsOneWidget);
        expect(find.text(enStrings.profile_personal_section), findsOneWidget);
        expect(find.text(enStrings.profile_work_section), findsOneWidget);
        expect(find.text(enStrings.resume), findsOneWidget);
        expect(find.text(enStrings.working_hours), findsOneWidget);
        expect(find.text(enStrings.requests), findsOneWidget);
        expect(find.text(enStrings.activity_log_title), findsOneWidget);
        expect(find.text('General Settings'), findsOneWidget);
        expect(find.text(enStrings.request_our_services), findsOneWidget);
        expect(
          find.text(enStrings.request_our_services_for_companies),
          findsOneWidget,
        );
        expect(
          tester.getTopLeft(find.text('General Settings')).dy,
          lessThan(
            tester.getTopLeft(find.text(enStrings.request_our_services)).dy,
          ),
        );
        expect(find.text(enStrings.whatsapp), findsNothing);
        expect(find.text(enStrings.call_us), findsNothing);
        expect(find.text('support@cashift.com.sa'), findsNothing);
        expect(find.text('cashift.com.sa'), findsNothing);
        expect(find.text(enStrings.change_language_label), findsOneWidget);
        expect(find.text(enStrings.logout), findsOneWidget);
        expect(find.text(enStrings.delete_account), findsOneWidget);
        expect(
          Directionality.of(tester.element(find.byType(Scaffold))),
          TextDirection.ltr,
        );
        expect(tester.takeException(), isNull);

        await _maybeCaptureScreenshot(
          tester: tester,
          boundaryKey: boundaryKey,
          fileName: 'profile_screen_en.png',
        );
      },
    );

    testWidgets('emits LogoutState and DeleteAccountState on tap',
        (tester) async {
      final emitted = <ProfileUiState>[];

      await tester.pumpWidget(
        _buildTestApp(
          locale: const Locale('ar'),
          profileData: _buildSampleProfile(name: 'أحمد محمد'),
          onUpdateState: emitted.add,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text(arStrings.logout));
      await tester.tap(find.text(arStrings.logout));
      await tester.pump();
      expect(emitted.last, isA<LogoutState>());

      await tester.ensureVisible(find.text(arStrings.delete_account));
      await tester.tap(find.text(arStrings.delete_account));
      await tester.pump();
      expect(emitted.last, isA<DeleteAccountState>());
    });
  });
}
