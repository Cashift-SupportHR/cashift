import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../../core/services/routes.dart';
import '../../../data/repositories/local/local_repository.dart';
import '../../adminFeatures/di/injector.dart';

class SplashScreen extends StatefulWidget {
  static void restartApp(BuildContext context) {}

  @override
  State<StatefulWidget> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _loadTimeout = Duration(seconds: 5);
  static const _endGracePeriod = Duration(seconds: 2);

  late final VideoPlayerController _controller;
  Timer? _fallbackTimer;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset('assets/videos/splash3.mp4');
    _playVideo();
  }

  /// Plays the intro video. The app continues without it when the video can't
  /// load or play, so the user is never left on a blank screen.
  Future<void> _playVideo() async {
    _fallbackTimer = Timer(_loadTimeout, _finish);
    try {
      await _controller.initialize();
      if (!mounted || _finished) return;
      setState(() {});
      _controller.addListener(_onVideoChanged);
      _fallbackTimer?.cancel();
      _fallbackTimer = Timer(
        _controller.value.duration + _endGracePeriod,
        _finish,
      );
      await _controller.play();
    } catch (e) {
      debugPrint('Splash video failed: $e');
      _finish();
    }
  }

  void _onVideoChanged() {
    final value = _controller.value;
    if (value.hasError || value.position >= value.duration) _finish();
  }

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    _fallbackTimer?.cancel();
    _controller.removeListener(_onVideoChanged);
    handleNavigation();
  }

  void handleNavigation() {
    bool isFirstTime = checkFirstTime();
    if (!isFirstTime) {
      navigateToHome();
    } else {
      navigateToLandingPage();
    }
  }

  bool checkFirstTime() {
    try {
      return getIt<LocalRepository>().getFirstTime();
    } catch (e) {
      return true;
    }
  }

  void navigateToHome() {
    Navigator.pushReplacementNamed(
       context, Routes.home);
  }

  void navigateToLandingPage() {
    Navigator.pushReplacementNamed(
       context, Routes.landingPage);
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _controller.removeListener(_onVideoChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        alignment: Alignment.center,
        child: VideoPlayer(_controller),
      ),
    );
  }
}
