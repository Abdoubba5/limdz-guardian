import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Route paths — all named for easy navigation
abstract class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String verifyPhone = '/auth/verify';
  static const String pin = '/auth/pin';
  static const String home = '/home';
  static const String sos = '/sos';
  static const String sosActive = '/sos/active';
  static const String contacts = '/contacts';
  static const String contactAdd = '/contacts/add';
  static const String contactEdit = '/contacts/edit/:id';
  static const String medical = '/medical';
  static const String medicalEdit = '/medical/edit';
  static const String medicalQr = '/medical/qr';
  static const String family = '/family';
  static const String familyTracking = '/family/tracking';
  static const String familyZones = '/family/zones';
  static const String incidents = '/incidents';
  static const String incidentNew = '/incidents/new';
  static const String incidentDetail = '/incidents/:id';
  static const String aiAssistant = '/ai';
  static const String safetyModes = '/modes';
  static const String history = '/history';
  static const String settings = '/settings';
  static const String profile = '/profile';
  static const String privacy = '/privacy';
  static const String terms = '/terms';
}

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> shellNavigatorKey = GlobalKey<NavigatorState>();

GoRouter buildAppRouter({required bool isLoggedIn, required bool onboardingDone}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final path = state.matchedLocation;
      final authRoutes = [AppRoutes.login, AppRoutes.register, AppRoutes.verifyPhone, AppRoutes.pin];
      final isAuthRoute = authRoutes.contains(path);

      if (!onboardingDone && path != AppRoutes.onboarding && path != AppRoutes.splash) {
        return AppRoutes.onboarding;
      }
      if (!isLoggedIn && !isAuthRoute && path != AppRoutes.onboarding && path != AppRoutes.splash) {
        return AppRoutes.login;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (c, s) => const _PlaceholderScreen(label: 'Splash'),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (c, s) => const _PlaceholderScreen(label: 'Onboarding'),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (c, s) => const _PlaceholderScreen(label: 'Login'),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (c, s) => const _PlaceholderScreen(label: 'Register'),
      ),

      // ─── Shell with Bottom Nav ─────────────────────────────────────────────
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) {
          return _AppShell(child: child);
        },
        routes: [
          GoRoute(path: AppRoutes.home, builder: (c, s) => const _PlaceholderScreen(label: 'Home')),
          GoRoute(path: AppRoutes.sos, builder: (c, s) => const _PlaceholderScreen(label: 'SOS')),
          GoRoute(path: AppRoutes.contacts, builder: (c, s) => const _PlaceholderScreen(label: 'Contacts')),
          GoRoute(path: AppRoutes.medical, builder: (c, s) => const _PlaceholderScreen(label: 'Medical')),
          GoRoute(path: AppRoutes.aiAssistant, builder: (c, s) => const _PlaceholderScreen(label: 'AI')),
          GoRoute(path: AppRoutes.incidents, builder: (c, s) => const _PlaceholderScreen(label: 'Incidents')),
          GoRoute(path: AppRoutes.family, builder: (c, s) => const _PlaceholderScreen(label: 'Family')),
          GoRoute(path: AppRoutes.settings, builder: (c, s) => const _PlaceholderScreen(label: 'Settings')),
          GoRoute(path: AppRoutes.history, builder: (c, s) => const _PlaceholderScreen(label: 'History')),
          GoRoute(path: AppRoutes.profile, builder: (c, s) => const _PlaceholderScreen(label: 'Profile')),
          GoRoute(path: AppRoutes.safetyModes, builder: (c, s) => const _PlaceholderScreen(label: 'Safety Modes')),
        ],
      ),

      // ─── Full Screen Overlays ──────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.sosActive,
        builder: (c, s) => const _PlaceholderScreen(label: 'SOS Active'),
      ),
    ],
  );
}

// ─── App Shell (Bottom Navigation) ──────────────────────────────────────────
class _AppShell extends StatelessWidget {
  final Widget child;
  const _AppShell({required this.child});

  static const _tabs = [
    (icon: Icons.home_rounded, label: 'الرئيسية', route: AppRoutes.home),
    (icon: Icons.warning_rounded, label: 'SOS', route: AppRoutes.sos),
    (icon: Icons.location_on_rounded, label: 'العائلة', route: AppRoutes.family),
    (icon: Icons.medical_information_rounded, label: 'الطبي', route: AppRoutes.medical),
    (icon: Icons.people_rounded, label: 'جهات الاتصال', route: AppRoutes.contacts),
    (icon: Icons.smart_toy_rounded, label: 'المساعد', route: AppRoutes.aiAssistant),
    (icon: Icons.report_rounded, label: 'البلاغات', route: AppRoutes.incidents),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: _GuardianBottomNav(),
    );
  }
}

class _GuardianBottomNav extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0D1F17),
        border: Border(top: BorderSide(color: Color(0xFF1A3227), width: 1)),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _AppShell._tabs.map((tab) {
              return _NavItem(icon: tab.icon, label: tab.label, route: tab.route);
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;

  const _NavItem({required this.icon, required this.label, required this.route});

  @override
  Widget build(BuildContext context) {
    final current = GoRouterState.of(context).matchedLocation;
    final selected = current == route;
    return GestureDetector(
      onTap: () => context.go(route),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: selected
            ? BoxDecoration(
                color: const Color(0x2000C16A),
                borderRadius: BorderRadius.circular(12),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: selected ? const Color(0xFF00C16A) : const Color(0xFF6B8C7A), size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 9,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                color: selected ? const Color(0xFF00C16A) : const Color(0xFF6B8C7A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  final String label;
  const _PlaceholderScreen({required this.label});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text(label, style: const TextStyle(color: Colors.white))),
    );
  }
}
