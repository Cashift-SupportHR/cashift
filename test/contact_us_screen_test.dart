import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shiftapp/core/services/material_app_config.dart';
import 'package:shiftapp/l10n/app_localizations.dart';
import 'package:shiftapp/l10n/app_localizations_ar.dart';
import 'package:shiftapp/l10n/app_localizations_en.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/data/models/contact_us_params.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/domain/entities/contact_info.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/presentation/pages/contact_us_screen.dart';
import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/shared/components/dialogs_manager.dart';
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
  required ContactInfo? contactInfo,
  required Function(ContactUsParams) onSubmit,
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
              body: ContactUsScreen(
                contactInfo: contactInfo,
                onSubmit: onSubmit,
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
  bool precacheWhatsapp = false,
}) async {
  final outDir = Platform.environment['CONTACT_US_SCREENSHOT_DIR'];
  if (outDir == null || outDir.isEmpty) return;

  if (precacheWhatsapp) {
    final ctx = boundaryKey.currentContext!;
    await tester.runAsync(() async {
      await precacheImage(const AssetImage('images/whatsapp.png'), ctx);
    });
  }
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

  group('ContactUsScreen', () {
    testWidgets('renders form cleanly in Arabic (RTL) without overflow and hides channels when null', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 1020 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final boundaryKey = GlobalKey();

      await tester.pumpWidget(
        _buildTestApp(
          locale: const Locale('ar'),
          contactInfo: null,
          onSubmit: (_) {},
          boundaryKey: boundaryKey,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(arStrings.request_our_services), findsOneWidget);
      expect(find.text(arStrings.request_our_services_for_companies), findsOneWidget);
      expect(find.text(arStrings.client_lead_company_name), findsOneWidget);
      expect(find.text(arStrings.client_lead_cr_number), findsOneWidget);
      expect(find.text(arStrings.client_lead_phone), findsOneWidget);
      expect(find.text(arStrings.client_lead_business_field), findsOneWidget);
      expect(find.text(arStrings.client_lead_notes), findsOneWidget);
      expect(find.text(arStrings.submit_service_request), findsOneWidget);
      expect(find.text(arStrings.contact_us_direct_channels), findsNothing);
      expect(find.text(arStrings.whatsapp), findsNothing);
      expect(find.byType(TextFormField), findsNWidgets(5));
      expect(
        Directionality.of(tester.element(find.byType(Scaffold).first)),
        TextDirection.rtl,
      );
      expect(tester.takeException(), isNull);

      await _maybeCaptureScreenshot(
        tester: tester,
        boundaryKey: boundaryKey,
        fileName: 'contact_us_v2_ar.png',
      );
    });

    testWidgets('hides WhatsApp completely when whatsAppUrl is null', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 1140 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildTestApp(
          locale: const Locale('en'),
          contactInfo: const ContactInfo(
            email: 'info@example.com',
            website: 'https://example.com',
            whatsAppNumber: null,
            whatsAppUrl: null,
          ),
          onSubmit: (_) {},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(enStrings.contact_us_direct_channels), findsOneWidget);
      expect(find.text('info@example.com'), findsOneWidget);
      expect(find.text('https://example.com'), findsOneWidget);
      expect(find.text(enStrings.whatsapp), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows Email, Website, and WhatsApp when all are provided', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 1200 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final boundaryKey = GlobalKey();

      await tester.pumpWidget(
        _buildTestApp(
          locale: const Locale('ar'),
          contactInfo: const ContactInfo(
            email: 'info@cashift.com.sa',
            website: 'https://cashift.com.sa',
            whatsAppNumber: '+966500000000',
            whatsAppUrl: 'https://wa.me/966500000000',
          ),
          onSubmit: (_) {},
          boundaryKey: boundaryKey,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(arStrings.contact_us_direct_channels), findsOneWidget);
      expect(find.text('info@cashift.com.sa'), findsOneWidget);
      expect(find.text('https://cashift.com.sa'), findsOneWidget);
      expect(find.text(arStrings.whatsapp), findsOneWidget);
      expect(find.text('+966500000000'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await _maybeCaptureScreenshot(
        tester: tester,
        boundaryKey: boundaryKey,
        fileName: 'contact_us_v2_channels_ar.png',
        precacheWhatsapp: true,
      );
    });

    testWidgets('validates required fields and shows Cashift success dialog after submit', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 920 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      ContactUsParams? submitted;
      const liveServerMessage =
          'شكراً لتواصلك معنا، تم استلام طلبك وسيتم التواصل معك في أقرب وقت.';

      await tester.pumpWidget(
        Sizer(
          builder: (context, orientation, deviceType) {
            return GetMaterialApp(
              debugShowCheckedModeBanner: false,
              theme: MaterialAppConfig().theme,
              locale: const Locale('ar'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: _DelayedChildHost(
                builder: (context) => Scaffold(
                  backgroundColor: kBackground,
                  body: ContactUsScreen(
                    contactInfo: null,
                    onSubmit: (params) {
                      submitted = params;
                      DialogsManager.showSuccessDialog(
                        context,
                        message: liveServerMessage,
                        onClickOk: () => Navigator.pop(context),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      // Empty submit triggers validation
      await tester.ensureVisible(find.text(arStrings.submit_service_request));
      await tester.tap(find.text(arStrings.submit_service_request));
      await tester.pumpAndSettle();
      expect(submitted, isNull);
      expect(find.text(arStrings.client_lead_company_name_error), findsOneWidget);
      expect(find.text(arStrings.client_lead_cr_number_error), findsOneWidget);
      expect(find.text(arStrings.client_lead_phone_error), findsOneWidget);
      expect(find.text(arStrings.client_lead_business_field_error), findsOneWidget);

      // Fill valid test data matching live request
      await tester.enterText(find.byType(TextFormField).at(0), 'شركة تجربة لاختبار تطبيق كاشفت');
      await tester.enterText(find.byType(TextFormField).at(1), '1010998877');
      await tester.enterText(find.byType(TextFormField).at(2), '0501122334');
      await tester.enterText(find.byType(TextFormField).at(3), 'تقنية المعلومات - تجربة');
      await tester.enterText(find.byType(TextFormField).at(4), 'طلب تجربة تلقائي للتحقق من ربط التطبيق فقط');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text(arStrings.submit_service_request));
      await tester.tap(find.text(arStrings.submit_service_request));
      await tester.pumpAndSettle();

      expect(submitted, isNotNull);
      expect(submitted!.companyName, 'شركة تجربة لاختبار تطبيق كاشفت');
      expect(submitted!.commercialRegistrationNumber, '1010998877');
      expect(submitted!.phoneNumber, '0501122334');
      expect(submitted!.website, '');
      expect(find.text(liveServerMessage), findsOneWidget);

      final outDir = Platform.environment['CONTACT_US_SCREENSHOT_DIR'];
      if (outDir != null && outDir.isNotEmpty) {
        await tester.runAsync(() async {
          final rootRenderObject =
              tester.binding.renderViews.first as RenderView;
          final layer = rootRenderObject.debugLayer! as OffsetLayer;
          final image = await layer.toImage(
            Offset.zero & const Size(390 * 2, 920 * 2),
          );
          final byteData =
              await image.toByteData(format: ui.ImageByteFormat.png);
          image.dispose();
          if (byteData != null) {
            final outFile = File(
              '$outDir${Platform.pathSeparator}contact_us_after_submit_ar.png',
            );
            outFile.parent.createSync(recursive: true);
            outFile.writeAsBytesSync(byteData.buffer.asUint8List());
          }
        });
      }
    });
  });
}
