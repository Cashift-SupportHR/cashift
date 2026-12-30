import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shiftapp/core/services/attendance_trace.dart';
import 'package:shiftapp/data/models/attendance/attendance_config_dto.dart';
import 'package:shiftapp/data/models/attendance/attendance_shift_dto.dart';
import 'package:shiftapp/data/models/logger/logger_params.dart';
import 'package:shiftapp/data/repositories/logger/logger_repository.dart';
import 'package:shiftapp/data/repositories/user/user_repository.dart';
import 'package:shiftapp/presentation/adminFeatures/di/injector.dart';

class _MockLoggerRepository extends Mock implements LoggerRepository {}

class _MockUserRepository extends Mock implements UserRepository {}

class _FakePathProvider extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _FakePathProvider(this.path);

  final String path;

  @override
  Future<String?> getApplicationDocumentsPath() async => path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late _MockLoggerRepository logger;
  late List<LoggerParams> sent;
  FlutterExceptionHandler? flutterOnError;
  bool Function(Object, StackTrace)? platformOnError;

  setUpAll(() => registerFallbackValue(LoggerParams()));

  setUp(() async {
    flutterOnError = FlutterError.onError;
    platformOnError = PlatformDispatcher.instance.onError;
    dir = await Directory.systemTemp.createTemp('attendance_trace');
    PathProviderPlatform.instance = _FakePathProvider(dir.path);
    sent = [];
    logger = _MockLoggerRepository();
    when(() => logger.sendLog(any())).thenAnswer((invocation) async {
      sent.add(invocation.positionalArguments.first as LoggerParams);
    });
    await getIt.reset();
    getIt.registerSingleton<LoggerRepository>(logger);
    getIt.registerSingleton<UserRepository>(_MockUserRepository());
    AttendanceTrace.resetForTest();
  });

  tearDown(() async {
    AttendanceTrace.resetForTest();
    FlutterError.onError = flutterOnError;
    PlatformDispatcher.instance.onError = platformOnError;
    await dir.delete(recursive: true);
  });

  test('a flow left open is sent as UnexpectedExit on the next launch',
      () async {
    await AttendanceTrace.init();
    AttendanceTrace.start(
      config: AttendanceConfigDto(qrcode: true, smile: true),
      shift: AttendanceShiftDto(fingerType: 1, presentType: []),
      presentId: 1,
    );
    AttendanceTrace.step('FaceSuccess');
    await pumpEventQueue();
    sent.clear(); // the config warning (empty PresentType)

    // The app is closed suddenly here, then launched again.
    AttendanceTrace.resetForTest();
    await AttendanceTrace.init();
    await pumpEventQueue();

    expect(sent, hasLength(1));
    expect(sent.single.tagName, 'UnexpectedExit');
    expect(sent.single.error, contains('Last step: FaceSuccess'));
    expect(sent.single.object, contains('"FingerType":1'));
    expect(sent.single.object, contains('"qrcode":true'));
  });

  test('a finished flow sends nothing on the next launch', () async {
    await AttendanceTrace.init();
    AttendanceTrace.start(
      config: AttendanceConfigDto(qrcode: true),
      shift: AttendanceShiftDto(fingerType: 1, presentType: []),
    );
    AttendanceTrace.finish('AttendanceDone');
    await pumpEventQueue();
    sent.clear();

    AttendanceTrace.resetForTest();
    await AttendanceTrace.init();
    await pumpEventQueue();

    expect(sent, isEmpty);
  });

  test('an error that could not be sent is sent on the next launch', () async {
    when(() => logger.sendLog(any())).thenThrow(Exception('offline'));
    await AttendanceTrace.init();
    AttendanceTrace.start(config: AttendanceConfigDto(qrcode: true));
    AttendanceTrace.error('QrCameraError', Exception('camera busy'));
    AttendanceTrace.finish('AttendanceBack');
    await pumpEventQueue();

    when(() => logger.sendLog(any())).thenAnswer((invocation) async {
      sent.add(invocation.positionalArguments.first as LoggerParams);
    });
    AttendanceTrace.resetForTest();
    await AttendanceTrace.init();
    await pumpEventQueue();

    expect(sent.map((e) => e.tagName), ['QrCameraError']);
    expect(sent.single.error, contains('camera busy'));
  });

  test('PresentType empty or FingerType 0 is reported as a warning', () async {
    await AttendanceTrace.init();
    AttendanceTrace.start(
      config: AttendanceConfigDto(qrcode: true),
      shift: AttendanceShiftDto(fingerType: 0, presentType: []),
    );
    await pumpEventQueue();

    expect(sent.map((e) => e.tagName), ['AttendanceConfigWarning']);
  });
}
