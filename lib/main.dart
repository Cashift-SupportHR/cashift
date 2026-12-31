import 'dart:convert';
import 'dart:io';

import 'package:firebase_config/firebase_config.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
 import 'package:get/get.dart';
import 'package:chucker_flutter/chucker_flutter.dart';
import 'package:shiftapp/config.dart';
import 'package:shiftapp/data/datasources/remote/base_client.dart';
import 'package:shiftapp/data/repositories/local/local_repository.dart';
import 'package:shiftapp/domain/entities/shared/notification_types.dart';
import 'package:shiftapp/presentation/adminFeatures/di/injector.dart';
 import 'package:shiftapp/presentation/presentationUser/profile/view/bloc/profile_cubit.dart';
import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/shared/check_face_recognation/cubit/check_face_recognation_cubit.dart';
import 'package:shiftapp/presentation/shared/components/adminToggle/cubit/admin_toggle_cubit.dart';
import 'package:shiftapp/presentation/shared/components/restart_app_widget.dart';
import 'package:sizer/sizer.dart';
import 'core/services/attendance_trace.dart';
import 'core/services/firebase_notification.dart';
import 'core/services/material_app_config.dart';
import 'core/services/routes.dart';
import 'core/services/security/device_security_service.dart';
import 'core/services/security/unsupported_device_screen.dart';
import 'data/datasources/remote/logger/app_loogers.dart';
import 'data/models/notification_offers/notification_offer_params.dart';
 import 'data/repositories/profile/profile_repository.dart';
import 'data/repositories/resume/resume_repository.dart';
import 'data/repositories/user/user_repository.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // The app must open even if Firebase or notifications fail to start.
  await _runStartupStep(
    'firebase',
    () => FirebaseBootstrapper.initFirebase(languageCode: ''),
  );
  await _runStartupStep(
    'notifications',
    () => FirebaseNotifications.firebaseInitNotifications(),
  );
  ChuckerFlutter.showOnRelease = true;
  AppLoggers.setupLogger();

  await _runStartupStep(
    'crashlytics log',
    () => FirebaseBootstrapper.crashlytics.log('Application started'),
  );

  await configureDependencies();
  final headerInterceptor = HeaderInterceptor(
    getIt.get<UserRepository>(),
    getIt.get<LocalRepository>(),
    device: getIt.get(),
    loggerRepository: getIt.get(),
    authSessionManager: getIt.get(),
    isRequiredAuth: true,
  );
  await getIt.registerSingleton(headerInterceptor);

  await getIt.registerSingleton(
    ClientCreator(interceptor: headerInterceptor).create(),
  );

  getIt.registerSingleton(AdminToggleCubit(
      getIt.get<ProfileRepository>(), getIt.get<UserRepository>(),getIt.get<ProfileRepository>()
  ));
  getIt.registerSingleton(CheckFaceRecogenationCubit(
    getIt.get<ProfileRepository>(), getIt.get<UserRepository>(),
    getIt.get<ResumeRepository>(),
  ));

  HttpOverrides.global = MyHttpOverrides();

  // Sends the attendance errors left by the last run (e.g. a sudden close).
  await _runStartupStep('attendance trace', AttendanceTrace.init);


  final securityStatus = await DeviceSecurityService.checkDeviceSecurity();
  if (securityStatus != DeviceSecurityStatus.secure && !Config.isTestVersion) {
    final localRepo = getIt.get<LocalRepository>();
    runApp(
      UnsupportedDeviceScreen(
        status: securityStatus,
        locale: Locale(localRepo.getLocal()),
      ),
    );
  } else {
    runApp(const RestartWidget(child: MyApp()));
  }
  // runApp(device_preview.DevicePreview(
  //   enabled: !kReleaseMode,
  //   builder: (context) => const RestartWidget(child: MyApp()), // Wrap your app
  // ));
}

/// Runs an optional startup step without letting an error or a hang keep the
/// user on a blank screen before [runApp].
Future<void> _runStartupStep(
  String name,
  Future<dynamic> Function() step,
) async {
  try {
    await step().timeout(const Duration(seconds: 5));
  } catch (e, s) {
    debugPrint('Startup step "$name" failed: $e\n$s');
  }
}

final GlobalKey<NavigatorState> navigatorKey = new GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localRepo = getIt.get<LocalRepository>();
    try {
      FirebaseNotifications.initFcm(context, localRepo.getLocal());
    } catch (e) {}
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: kAppBarColor, //or set color with: Color(0xFF0000FF)
      statusBarIconBrightness: Brightness.dark,
    ));
    return BlocProvider(
      create: (c) {
        return ProfileCubit(getIt.get(), getIt.get(), getIt.get(), getIt.get());
      },
      child: Sizer(
        builder: (BuildContext context, Orientation orientation,
            deviceType) {
          return GetMaterialApp(
            navigatorObservers: [ChuckerFlutter.navigatorObserver],
            theme: MaterialAppConfig().theme,
            navigatorKey: navigatorKey,
            locale: Locale(localRepo.getLocal()),
            localizationsDelegates: MaterialAppConfig().localizationsDelegates,
            supportedLocales: const [
              Locale('en', ''), // English, no country code
              Locale('ar', ''), // Arabic, no country code
            ],
            routes: Routes.routes,
            initialRoute: Routes.splash,
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}

Future onSelectNotification(payload,BuildContext context) async {
  try {
    Map valueMap = json.decode(payload);

    print('onSelectNotification ${valueMap}');
    final type = valueMap.containsKey('notificationType')
        ? valueMap['notificationType']
        : '';

    if (type == NotificationTypes.CONFIRMATION) {
      Navigator.pushNamed(Get.context!, Routes.activitylog);
    }
    if (type == NotificationTypes.OFFERS) {
      final offersParamsMap = valueMap['objects'];
      Map map = json.decode(offersParamsMap);
      print('ONOFFERS ${map}');
      final params = NotificationOfferParams.fromJson(
          map.map((key, value) => MapEntry(key.toString(), value)));
      Navigator.pushNamed(context, Routes.notificationOffers,
          arguments: params);
    }
    if (type == NotificationTypes.Violations) {
      Navigator.pushNamed(context, Routes.violations);
    }
    if (type.toString().startsWith('/')) {
      Navigator.pushNamed(context, type.toString());
    }
  } catch (e) {
    print('${e}');
  }
}
