import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'presentation/providers/app_state_provider.dart';
import 'presentation/screens/splash/splash_screen.dart';
import 'presentation/screens/onboarding/onboarding_screen.dart';
import 'presentation/screens/onboarding/safety_mode_screen.dart';
import 'presentation/screens/auth/auth_screens.dart';
import 'presentation/screens/home/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF080F0B),
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppStateProvider()..init(),
      child: const LimDzGuardianApp(),
    ),
  );
}

class LimDzGuardianApp extends StatelessWidget {
  const LimDzGuardianApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      home: const _FlowRouter(),
    );
  }
}

class _FlowRouter extends StatelessWidget {
  const _FlowRouter();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, animation) =>
          FadeTransition(opacity: animation, child: child),
      child: _buildScreen(state),
    );
  }

  Widget _buildScreen(AppStateProvider state) {
    switch (state.flow) {
      case AppFlow.splash:
        return SplashScreen(
          key: const ValueKey('splash'),
          onFinished: () {},
        );
      case AppFlow.onboarding:
        return OnboardingScreen(
          key: const ValueKey('onboarding'),
          onDone: state.finishOnboarding,
        );
      case AppFlow.login:
      case AppFlow.otp:
        return LoginScreen(
          key: const ValueKey('login'),
          onLoginSuccess: state.onAuthSuccess,
          onGoRegister: state.goToRegister,
        );
      case AppFlow.register:
        return RegisterScreen(
          key: const ValueKey('register'),
          onRegisterSuccess: state.onAuthSuccess,
          onGoLogin: state.goToLogin,
        );
      case AppFlow.modeSelect:
        return SafetyModeScreen(
          key: const ValueKey('mode-select'),
          onDone: () => state.onModeSelected(state.safetyMode),
        );
      case AppFlow.home:
        return HomeScreen(key: const ValueKey('home'));
    }
  }
}
