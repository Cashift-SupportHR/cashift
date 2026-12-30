import 'dart:convert';
import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shiftapp/data/models/attendance/attendance_config_dto.dart';
import 'package:shiftapp/data/models/attendance/attendance_shift_dto.dart';
import 'package:shiftapp/data/models/logger/logger_params.dart';
import 'package:shiftapp/data/repositories/logger/logger_repository.dart';
import 'package:shiftapp/data/repositories/user/user_repository.dart';
import 'package:shiftapp/presentation/adminFeatures/di/injector.dart';
import 'package:shiftapp/presentation/shared/components/datepicker/package_info.dart';

/// Traces the attendance flow (face print -> QR -> register) and sends its
/// errors to AddTransactionMobileLog.
///
/// Every step is written to a file right away (flushed), so when the app is
/// closed suddenly by a native crash that Dart can't catch, the next launch
/// still knows the last step reached and sends it as `UnexpectedExit`.
/// Errors that couldn't be sent (no network, app closed) stay in the file and
/// are sent on the next launch.
class AttendanceTrace with WidgetsBindingObserver {
  AttendanceTrace._();

  static final AttendanceTrace _instance = AttendanceTrace._();

  static const _fileName = 'attendance_trace.json';
  static const _maxSteps = 30;

  static File? _file;
  static String _description = '';

  /// The open attendance flow: {startedAt, object, steps: [{tag, at}]}.
  static Map<String, dynamic>? _session;

  /// Logs waiting to be sent (LoggerParams json).
  static final List<Map<String, dynamic>> _pending = [];

  static bool _sending = false;

  /// Call once at startup, after the dependencies are configured.
  static Future<void> init() async {
    try {
      _description = await _buildDescription();
      final dir = await getApplicationDocumentsDirectory();
      _file = File('${dir.path}/$_fileName');
      _restore();
      _installErrorHooks();
      WidgetsBinding.instance.addObserver(_instance);
      flushPending();
    } catch (e) {
      debugPrint('AttendanceTrace init failed: $e');
    }
  }

  /// Starts tracing a new attendance flow.
  static void start({
    required AttendanceConfigDto config,
    AttendanceShiftDto? shift,
    int? presentId,
  }) {
    final presentType = shift?.presentType;
    _session = {
      'startedAt': DateTime.now().toIso8601String(),
      'object': jsonEncode({
        'FingerType': shift?.fingerType,
        'PresentType': presentType?.map((e) => e.toJson()).toList(),
        'AttendanceConfig': config.toJson(),
        'PresentId': presentId,
      }),
      'steps': <Map<String, dynamic>>[],
    };
    step('OpenAttendance');
    if (shift != null &&
        ((presentType?.isEmpty ?? true) || shift.fingerType == 0)) {
      _enqueue(
        tag: 'AttendanceConfigWarning',
        error: 'PresentType is ${presentType == null ? 'null' : 'empty'}'
            ' or FingerType = ${shift.fingerType}',
      );
    }
    _save();
  }

  /// Records that the flow reached [tag].
  static void step(String tag, {String? detail}) {
    final session = _session;
    if (session == null) return;
    final steps = (session['steps'] as List);
    steps.add({
      'tag': tag,
      'at': DateTime.now().toIso8601String(),
      if (detail != null) 'detail': detail,
    });
    if (steps.length > _maxSteps) steps.removeAt(0);
    _save();
  }

  /// Sends an error that happened at [tag], with its stack trace.
  static void error(String tag, Object error, [StackTrace? stack]) {
    step(tag, detail: error.toString());
    _enqueue(tag: tag, error: '$error\n${stack ?? StackTrace.current}');
  }

  /// Ends the flow normally (registered, or the user left the screen).
  static void finish(String tag) {
    if (_session == null) return;
    step(tag);
    _session = null;
    _save();
  }

  /// Sends the logs that are waiting, oldest first.
  static Future<void> flushPending() async {
    if (_sending || _pending.isEmpty) return;
    _sending = true;
    try {
      final logger = getIt.get<LoggerRepository>();
      while (_pending.isNotEmpty) {
        final params = LoggerParams.fromJson(_pending.first);
        await logger.sendLog(params);
        _pending.removeAt(0);
        _save();
      }
    } catch (e) {
      debugPrint('AttendanceTrace send failed, kept for next launch: $e');
    } finally {
      _sending = false;
    }
  }

  /// Forgets the in-memory state, as a new launch would.
  @visibleForTesting
  static void resetForTest() {
    WidgetsBinding.instance.removeObserver(_instance);
    _file = null;
    _session = null;
    _pending.clear();
    _sending = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) step('AppBackground');
    if (state == AppLifecycleState.resumed) step('AppResumed');
  }

  static void _enqueue({required String tag, required String error}) {
    _pending.add(LoggerParams(
      tagName: tag,
      description: _description,
      error: error,
      object: _session?['object'] as String?,
      phoneNumber: _phoneNumber(),
    ).toJson());
    _save();
    flushPending();
  }

  /// Reads the file left by the last run. A flow still open there means the
  /// app was closed in the middle of it.
  static void _restore() {
    final file = _file;
    if (file == null || !file.existsSync()) return;
    try {
      final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      _pending.addAll(
          (data['pending'] as List? ?? []).cast<Map<String, dynamic>>());
      final session = data['session'] as Map<String, dynamic>?;
      if (session != null) {
        final steps = (session['steps'] as List? ?? []);
        final last = steps.isNotEmpty ? steps.last as Map : null;
        _pending.add(LoggerParams(
          tagName: 'UnexpectedExit',
          description: data['description'] as String? ?? _description,
          error: 'The app was closed during attendance.'
              ' Last step: ${last?['tag']} at ${last?['at']}'
              '${last?['tag'] == 'AppBackground' ? ' (app was in background)' : ''}'
              '\nSteps: ${jsonEncode(steps)}',
          object: session['object'] as String?,
          phoneNumber: data['phoneNumber'] as String? ?? _phoneNumber(),
        ).toJson());
      }
    } catch (e) {
      debugPrint('AttendanceTrace restore failed: $e');
    }
    _session = null;
    _save();
  }

  /// Writes synchronously and flushes, so the step survives a crash that
  /// follows it.
  static void _save() {
    final file = _file;
    if (file == null) return;
    try {
      file.writeAsStringSync(
        jsonEncode({
          'session': _session,
          'pending': _pending,
          'description': _description,
          'phoneNumber': _phoneNumber(),
        }),
        flush: true,
      );
    } catch (e) {
      debugPrint('AttendanceTrace save failed: $e');
    }
  }

  /// Uncaught Dart errors during the flow are sent too, then passed on to
  /// the handlers set before (Crashlytics).
  static void _installErrorHooks() {
    final previousFlutterOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (_session != null) {
        error('UncaughtError', details.exception, details.stack);
      }
      previousFlutterOnError?.call(details);
    };
    final previousPlatformOnError = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (exception, stack) {
      if (_session != null) error('UncaughtError', exception, stack);
      return previousPlatformOnError?.call(exception, stack) ?? false;
    };
  }

  static String? _phoneNumber() {
    try {
      return getIt.get<UserRepository>().getUser()?.phone;
    } catch (_) {
      return null;
    }
  }

  static Future<String> _buildDescription() async {
    final parts = <String>[];
    try {
      final info = await PackageInfo.fromPlatform();
      parts.add('App ${info.version} (${info.buildNumber})');
    } catch (_) {}
    try {
      final deviceInfo = DeviceInfoPlugin();
      if (Platform.isIOS) {
        final ios = await deviceInfo.iosInfo;
        parts.add('iOS ${ios.systemVersion}');
        parts.add(ios.utsname.machine);
      } else if (Platform.isAndroid) {
        final android = await deviceInfo.androidInfo;
        parts.add('Android ${android.version.release}'
            ' (SDK ${android.version.sdkInt})');
        parts.add('${android.manufacturer} ${android.model}');
      }
    } catch (_) {}
    return parts.join(' | ');
  }
}
