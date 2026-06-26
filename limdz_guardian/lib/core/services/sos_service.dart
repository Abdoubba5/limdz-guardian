import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:vibration/vibration.dart';
import '../constants/app_constants.dart';

enum SosState { idle, countdown, capturing, sending, active, cancelled, failed }

/// Core SOS orchestration service.
/// Handles the full emergency sequence:
/// 1. Countdown (with cancel window)
/// 2. Location capture
/// 3. Photo capture
/// 4. Audio recording
/// 5. Emergency packet dispatch (online + offline SMS fallback)
class SosService extends ChangeNotifier {
  SosState _state = SosState.idle;
  int _countdown = AppConstants.sosCountdownSeconds;
  Timer? _countdownTimer;
  Position? _capturedLocation;
  String? _capturedPhotoUrl;
  String? _capturedAudioUrl;
  String? _currentSosId;

  SosState get state => _state;
  int get countdown => _countdown;
  bool get isActive => _state == SosState.active;
  bool get isCountingDown => _state == SosState.countdown;
  Position? get capturedLocation => _capturedLocation;
  String? get currentSosId => _currentSosId;

  // ─── Trigger SOS ─────────────────────────────────────────────────────────────
  Future<void> triggerSos({bool silent = false}) async {
    if (_state != SosState.idle) return;

    _setState(SosState.countdown);
    _countdown = AppConstants.sosCountdownSeconds;

    if (!silent) {
      _startHapticFeedback();
    }

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (_countdown <= 0) {
        timer.cancel();
        await _executeEmergencySequence(silent: silent);
      } else {
        _countdown--;
        notifyListeners();
      }
    });
  }

  // ─── Cancel SOS ──────────────────────────────────────────────────────────────
  void cancelSos() {
    if (_state != SosState.countdown) return;
    _countdownTimer?.cancel();
    _setState(SosState.cancelled);
    Vibration.cancel();
    Future.delayed(const Duration(seconds: 1), () => _setState(SosState.idle));
  }

  // ─── Silent Emergency ────────────────────────────────────────────────────────
  Future<void> triggerSilentSos() async {
    await triggerSos(silent: true);
  }

  // ─── Emergency Sequence ──────────────────────────────────────────────────────
  Future<void> _executeEmergencySequence({bool silent = false}) async {
    try {
      // Step 1: Capture location
      _setState(SosState.capturing);
      await _captureLocation();

      // Step 2: Capture photo (skipped in silent mode)
      if (!silent) {
        await _capturePhoto();
      }

      // Step 3: Start audio recording
      await _startAudioRecording();

      // Step 4: Send emergency packet
      _setState(SosState.sending);
      await _dispatchEmergencyPacket(silent: silent);

      // Step 5: Activate SOS mode
      _setState(SosState.active);
      _currentSosId = DateTime.now().millisecondsSinceEpoch.toString();
      notifyListeners();
    } catch (e) {
      debugPrint('[SosService] Emergency sequence failed: $e');
      _setState(SosState.failed);
      // Attempt SMS fallback on any failure
      await _sendSmsFallback();
    }
  }

  // ─── Location Capture ────────────────────────────────────────────────────────
  Future<void> _captureLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }

      _capturedLocation = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: AppConstants.locationTimeoutSeconds),
      ).timeout(Duration(seconds: AppConstants.locationTimeoutSeconds));
    } catch (e) {
      debugPrint('[SosService] Location capture failed: $e');
      // Use last known location
      _capturedLocation = await Geolocator.getLastKnownPosition();
    }
  }

  // ─── Photo Capture ───────────────────────────────────────────────────────────
  Future<void> _capturePhoto() async {
    // Implemented via CameraService — placeholder
    debugPrint('[SosService] Photo capture initiated');
    await Future.delayed(const Duration(milliseconds: 500));
  }

  // ─── Audio Recording ─────────────────────────────────────────────────────────
  Future<void> _startAudioRecording() async {
    // Implemented via AudioService — placeholder
    debugPrint('[SosService] Audio recording started');
    await Future.delayed(const Duration(milliseconds: 300));
  }

  // ─── Emergency Packet Dispatch ───────────────────────────────────────────────
  Future<void> _dispatchEmergencyPacket({bool silent = false}) async {
    final packet = _buildEmergencyPacket(silent: silent);
    debugPrint('[SosService] Dispatching packet: $packet');
    // Push to Supabase + FCM via EmergencyRepository
    await Future.delayed(const Duration(milliseconds: 800));
  }

  // ─── SMS Fallback (Offline Mode) ─────────────────────────────────────────────
  Future<void> _sendSmsFallback() async {
    if (_capturedLocation == null) return;
    final lat = _capturedLocation!.latitude;
    final lng = _capturedLocation!.longitude;
    final message =
        '🆘 طوارئ! أحتاج مساعدة عاجلة.\n'
        'موقعي: https://maps.google.com/?q=$lat,$lng\n'
        'تطبيق LIM DZ Guardian';
    debugPrint('[SosService] Sending SMS fallback: $message');
    // sms_advanced call here
  }

  // ─── Haptic Pattern ──────────────────────────────────────────────────────────
  Future<void> _startHapticFeedback() async {
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(
        pattern: [0, 200, 100, 200, 100, 500],
        repeat: 0,
      );
    }
  }

  // ─── Packet Builder ──────────────────────────────────────────────────────────
  Map<String, dynamic> _buildEmergencyPacket({bool silent = false}) {
    return {
      'timestamp': DateTime.now().toIso8601String(),
      'latitude': _capturedLocation?.latitude,
      'longitude': _capturedLocation?.longitude,
      'accuracy': _capturedLocation?.accuracy,
      'photo_url': _capturedPhotoUrl,
      'audio_url': _capturedAudioUrl,
      'is_silent': silent,
      'app_version': AppConstants.version,
    };
  }

  // ─── Resolve SOS ─────────────────────────────────────────────────────────────
  Future<void> resolveSos() async {
    _countdownTimer?.cancel();
    Vibration.cancel();
    _capturedLocation = null;
    _capturedPhotoUrl = null;
    _capturedAudioUrl = null;
    _currentSosId = null;
    _setState(SosState.idle);
  }

  void _setState(SosState state) {
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }
}
