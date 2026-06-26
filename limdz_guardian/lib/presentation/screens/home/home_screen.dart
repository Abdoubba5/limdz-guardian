import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../widgets/home/safety_score_card.dart';
import '../../widgets/home/quick_actions_grid.dart';
import '../../widgets/home/emergency_numbers_bar.dart';
import '../../widgets/home/family_status_row.dart';
import '../../widgets/home/recent_incidents_list.dart';
import '../../widgets/common/glass_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: AppConstants.pulseInterval),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ─── Header ────────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: _HomeHeader(pulseAnimation: _pulseAnimation)
                .animate()
                .fadeIn(duration: 600.ms)
                .slideY(begin: -0.1, end: 0),
          ),

          // ─── Safety Score ──────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingL),
            sliver: SliverToBoxAdapter(
              child: SafetyScoreCard()
                  .animate(delay: 200.ms)
                  .fadeIn(duration: 500.ms)
                  .slideY(begin: 0.05, end: 0),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppConstants.spacingL)),

          // ─── Emergency Numbers ─────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingL),
            sliver: SliverToBoxAdapter(
              child: EmergencyNumbersBar()
                  .animate(delay: 300.ms)
                  .fadeIn(duration: 500.ms),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppConstants.spacingL)),

          // ─── Quick Actions ─────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingL),
            sliver: SliverToBoxAdapter(
              child: QuickActionsGrid()
                  .animate(delay: 400.ms)
                  .fadeIn(duration: 500.ms),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppConstants.spacingL)),

          // ─── Family Status ─────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingL),
            sliver: SliverToBoxAdapter(
              child: FamilyStatusRow()
                  .animate(delay: 500.ms)
                  .fadeIn(duration: 500.ms),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppConstants.spacingL)),

          // ─── Recent Incidents ──────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingL),
            sliver: SliverToBoxAdapter(
              child: RecentIncidentsList()
                  .animate(delay: 600.ms)
                  .fadeIn(duration: 500.ms),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}

// ─── Home Header ─────────────────────────────────────────────────────────────
class _HomeHeader extends StatelessWidget {
  final Animation<double> pulseAnimation;
  const _HomeHeader({required this.pulseAnimation});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppConstants.spacingL,
        MediaQuery.of(context).padding.top + AppConstants.spacingL,
        AppConstants.spacingL,
        AppConstants.spacingXXXL,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0D1F17), Color(0xFF080F0B)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Top Row ─────────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('مرحباً،', style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 2),
                  Text('أنت بأمان', style: AppTextStyles.headlineLarge.copyWith(
                    color: AppColors.primary,
                  )),
                ],
              ),
              Row(
                children: [
                  _StatusBadge(),
                  const SizedBox(width: AppConstants.spacingM),
                  _NotificationBell(),
                  const SizedBox(width: AppConstants.spacingM),
                  _AvatarButton(),
                ],
              ),
            ],
          ),

          const SizedBox(height: AppConstants.spacingXXXL),

          // ─── SOS Button ──────────────────────────────────────────────────
          Center(
            child: _SosButton(pulseAnimation: pulseAnimation),
          ),

          const SizedBox(height: AppConstants.spacingXXL),

          // ─── Tagline ─────────────────────────────────────────────────────
          Center(
            child: Text(
              AppConstants.tagline,
              style: AppTextStyles.tagline,
              textDirection: TextDirection.rtl,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── SOS Button ──────────────────────────────────────────────────────────────
class _SosButton extends StatelessWidget {
  final Animation<double> pulseAnimation;
  const _SosButton({required this.pulseAnimation});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () {
        // Navigate to SOS screen
        // context.go(AppRoutes.sos);
      },
      child: AnimatedBuilder(
        animation: pulseAnimation,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              // Outer pulse ring
              Transform.scale(
                scale: pulseAnimation.value * 1.15,
                child: Container(
                  width: AppConstants.sosBtnSize,
                  height: AppConstants.sosBtnSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.sosPulse,
                    border: Border.all(color: AppColors.sosTertiary, width: 1),
                  ),
                ),
              ),
              // Middle ring
              Transform.scale(
                scale: pulseAnimation.value * 1.07,
                child: Container(
                  width: AppConstants.sosBtnSize,
                  height: AppConstants.sosBtnSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.sosGlow.withOpacity(0.15),
                    border: Border.all(color: AppColors.sosSecondary.withOpacity(0.5), width: 1.5),
                  ),
                ),
              ),
              // Core button
              Container(
                width: AppConstants.sosBtnSize,
                height: AppConstants.sosBtnSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.sosRadialGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.sosGlow,
                      blurRadius: 32,
                      spreadRadius: 8,
                    ),
                    BoxShadow(
                      color: AppColors.dangerGlow.withOpacity(0.4),
                      blurRadius: 60,
                      spreadRadius: 20,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.shield_rounded, color: Colors.white, size: 40),
                    const SizedBox(height: 6),
                    Text('SOS', style: AppTextStyles.sosButton),
                    const SizedBox(height: 4),
                    Text(
                      'اضغط مطولاً',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Colors.white70,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primaryGlow,
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        border: Border.all(color: AppColors.primary.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text('آمن', style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary)),
        ],
      ),
    );
  }
}

class _NotificationBell extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(Icons.notifications_rounded, color: AppColors.textSecondary, size: 20),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.danger,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}

class _AvatarButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.person_rounded, color: Colors.black, size: 22),
    );
  }
}
