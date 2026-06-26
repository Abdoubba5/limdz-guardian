import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

enum AppFlow { splash, onboarding, login, register, otp, modeSelect, home }

class AppStateProvider extends ChangeNotifier {
  AppFlow _flow = AppFlow.splash;
  bool _isLoggedIn = false;
  bool _onboardingDone = false;
  String _safetyMode = AppConstants.modeDefault;
  String? _userId;

  AppFlow get flow => _flow;
  bool get isLoggedIn => _isLoggedIn;
  bool get onboardingDone => _onboardingDone;
  String get safetyMode => _safetyMode;
  String? get userId => _userId;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _onboardingDone = prefs.getBool(AppConstants.keyOnboardingDone) ?? false;
    _safetyMode = prefs.getString(AppConstants.keySelectedMode) ?? AppConstants.modeDefault;
    // TODO: check Supabase session
    _isLoggedIn = false;

    await Future.delayed(const Duration(milliseconds: 2800)); // splash duration

    if (!_onboardingDone) {
      _flow = AppFlow.onboarding;
    } else if (!_isLoggedIn) {
      _flow = AppFlow.login;
    } else {
      _flow = AppFlow.home;
    }
    notifyListeners();
  }

  void finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyOnboardingDone, true);
    _onboardingDone = true;
    _flow = AppFlow.login;
    notifyListeners();
  }

  void goToRegister() {
    _flow = AppFlow.register;
    notifyListeners();
  }

  void goToLogin() {
    _flow = AppFlow.login;
    notifyListeners();
  }

  void onAuthSuccess() {
    _flow = AppFlow.modeSelect;
    notifyListeners();
  }

  Future<void> onModeSelected(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keySelectedMode, mode);
    _safetyMode = mode;
    _isLoggedIn = true;
    _flow = AppFlow.home;
    notifyListeners();
  }

  Future<void> logout() async {
    // TODO: Supabase signOut
    _isLoggedIn = false;
    _userId = null;
    _flow = AppFlow.login;
    notifyListeners();
  }
}
