import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/services/sos_service.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> with TickerProviderStateMixin {
  late final SosService _sosService;
  late AnimationController _ringController;
  late AnimationController _bgController;
  late Animation<double> _ring1;
  late Animation<double> _ring2;
  late Animation<double> _ring3;
  late Animation<Color?> _bgColor;

  @override
  void initState() {
    super.initState();
    _sosService = SosService()..addListener(_onSosStateChange);

    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _ring1 = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ringController, curve: const Interval(0.0, 0.7, curve: Curves.easeOut)),
    );
    _ring2 = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ringController, curve: const Interval(0.2, 0.9, curve: Curves.easeOut)),
    );
    _ring3 = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ringController, curve: const Interval(0.4, 1.0, curve: Curves.easeOut)),
    );
    _bgColor = ColorTween(begin: AppColors.bgBase, end: const Color(0xFF1A0008)).animate(_bgController);
  }

  void _onSosStateChange() {
    setState(() {});
    if (_sosService.isActive) {
      _bgController.forward();
    } else {
      _bgController.reverse();
    }
  }

  @override
  void dispose() {
    _sosService.dispose();
    _ringController.dispose();
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bgColor,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: _bgColor.value,
          body: SafeArea(
            child: Column(
              children: [
                _SosAppBar(),
                Expanded(
                  child: _buildBody(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    switch (_sosService.state) {
      case SosState.idle:
        return _SosIdleView(
          ringController: _ringController,
          ring1: _ring1,
          ring2: _ring2,
          ring3: _ring3,
          onSosTrigger: () => _sosService.triggerSos(),
          onSilentTrigger: () => _sosService.triggerSilentSos(),
        );
      case SosState.countdown:
        return _SosCountdownView(
          countdown: _sosService.countdown,
          onCancel: _sosService.cancelSos,
        );
      case SosState.capturing:
        return const _SosCapturingView();
      case SosState.sending:
        return const _SosSendingView();
      case SosState.active:
        return _SosActiveView(
          sosId: _sosService.currentSosId ?? '',
          onResolve: _sosService.resolveSos,
        );
      case SosState.cancelled:
        return const _SosCancelledView();
      case SosState.failed:
        return _SosFailedView(onRetry: () => _sosService.triggerSos());
    }
  }
}

// ─── App Bar ─────────────────────────────────────────────────────────────────
class _SosAppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary, size: 18),
            ),
          ),
          const Spacer(),
          Text('نظام الطوارئ', style: AppTextStyles.headlineMedium),
          const Spacer(),
          const SizedBox(width: 40),
        ],
      ),
    );
  }
}

// ─── Idle State ──────────────────────────────────────────────────────────────
class _SosIdleView extends StatelessWidget {
  final AnimationController ringController;
  final Animation<double> ring1, ring2, ring3;
  final VoidCallback onSosTrigger;
  final VoidCallback onSilentTrigger;

  const _SosIdleView({
    required this.ringController,
    required this.ring1,
    required this.ring2,
    required this.ring3,
    required this.onSosTrigger,
    required this.onSilentTrigger,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // ─── Animated SOS Button ──────────────────────────────────────────
        Stack(
          alignment: Alignment.center,
          children: [
            // Ring 3 (outermost)
            AnimatedBuilder(
              animation: ring3,
              builder: (_, __) => Opacity(
                opacity: (1 - ring3.value).clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: 1.0 + ring3.value * 0.6,
                  child: Container(
                    width: AppConstants.sosBtnSize,
                    height: AppConstants.sosBtnSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.sosTertiary, width: 1),
                    ),
                  ),
                ),
              ),
            ),
            // Ring 2
            AnimatedBuilder(
              animation: ring2,
              builder: (_, __) => Opacity(
                opacity: (1 - ring2.value).clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: 1.0 + ring2.value * 0.4,
                  child: Container(
                    width: AppConstants.sosBtnSize,
                    height: AppConstants.sosBtnSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.sosSecondary.withOpacity(0.5), width: 1.5),
                    ),
                  ),
                ),
              ),
            ),
            // Ring 1 (inner)
            AnimatedBuilder(
              animation: ring1,
              builder: (_, __) => Opacity(
                opacity: (1 - ring1.value).clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: 1.0 + ring1.value * 0.2,
                  child: Container(
                    width: AppConstants.sosBtnSize,
                    height: AppConstants.sosBtnSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.sosPrimary.withOpacity(0.7), width: 2),
                    ),
                  ),
                ),
              ),
            ),
            // Core Button
            GestureDetector(
              onLongPress: onSosTrigger,
              child: Container(
                width: AppConstants.sosBtnSize,
                height: AppConstants.sosBtnSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.sosRadialGradient,
                  boxShadow: [
                    BoxShadow(color: AppColors.sosGlow, blurRadius: 40, spreadRadius: 10),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.shield_rounded, color: Colors.white, size: 44),
                    const SizedBox(height: 8),
                    Text('SOS', style: AppTextStyles.sosButton),
                    const SizedBox(height: 4),
                    Text('اضغط ٣ ثوانٍ', style: AppTextStyles.labelSmall.copyWith(color: Colors.white70)),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 48),

        // ─── Silent Emergency ─────────────────────────────────────────────
        GestureDetector(
          onTap: onSilentTrigger,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(AppConstants.radiusFull),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.volume_off_rounded, color: AppColors.warning, size: 20),
                const SizedBox(width: 8),
                Text('طوارئ صامتة', style: AppTextStyles.titleMedium.copyWith(color: AppColors.warning)),
              ],
            ),
          ),
        ).animate(delay: 300.ms).fadeIn(),

        const SizedBox(height: 40),

        // ─── Instruction ──────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            'اضغط مطولاً على زر SOS لمدة ٣ ثوانٍ لإرسال إشارة الطوارئ تلقائياً إلى جهات الاتصال الموثوقة',
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
          ),
        ).animate(delay: 400.ms).fadeIn(),
      ],
    );
  }
}

// ─── Countdown State ─────────────────────────────────────────────────────────
class _SosCountdownView extends StatelessWidget {
  final int countdown;
  final VoidCallback onCancel;
  const _SosCountdownView({required this.countdown, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('إرسال الطوارئ في', style: AppTextStyles.bodyMedium),
        const SizedBox(height: 16),
        Text(
          '$countdown',
          style: AppTextStyles.displayLarge.copyWith(color: AppColors.danger, fontSize: 96),
        ).animate(key: ValueKey(countdown)).scale(begin: const Offset(1.3, 1.3), end: const Offset(1.0, 1.0)),
        const SizedBox(height: 32),
        GestureDetector(
          onTap: onCancel,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(AppConstants.radiusFull),
              border: Border.all(color: AppColors.border, width: 2),
            ),
            child: Text('إلغاء', style: AppTextStyles.headlineMedium),
          ),
        ),
      ],
    );
  }
}

// ─── Capturing State ─────────────────────────────────────────────────────────
class _SosCapturingView extends StatelessWidget {
  const _SosCapturingView();
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(color: AppColors.danger, strokeWidth: 3),
        const SizedBox(height: 24),
        Text('جاري التقاط الموقع والبيانات...', style: AppTextStyles.headlineMedium),
      ],
    );
  }
}

// ─── Sending State ───────────────────────────────────────────────────────────
class _SosSendingView extends StatelessWidget {
  const _SosSendingView();
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3),
        const SizedBox(height: 24),
        Text('جاري إرسال الطوارئ...', style: AppTextStyles.headlineMedium.copyWith(color: AppColors.primary)),
      ],
    );
  }
}

// ─── Active State ────────────────────────────────────────────────────────────
class _SosActiveView extends StatelessWidget {
  final String sosId;
  final VoidCallback onResolve;
  const _SosActiveView({required this.sosId, required this.onResolve});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.dangerGlow,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.danger, width: 2),
          ),
          child: const Icon(Icons.shield_rounded, color: AppColors.danger, size: 60),
        ).animate().scale(curve: Curves.elasticOut),
        const SizedBox(height: 24),
        Text('تم إرسال طلب المساعدة', style: AppTextStyles.headlineLarge.copyWith(color: AppColors.danger)),
        const SizedBox(height: 8),
        Text('إلى جهات الاتصال الموثوقة', style: AppTextStyles.bodyMedium),
        const SizedBox(height: 8),
        Text('SOS ID: #$sosId', style: AppTextStyles.labelMedium.copyWith(color: AppColors.textMuted)),
        const SizedBox(height: 40),
        GestureDetector(
          onTap: onResolve,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(AppConstants.radiusFull),
            ),
            child: Text('إلغاء التنبيه', style: AppTextStyles.titleLarge.copyWith(color: Colors.black)),
          ),
        ),
      ],
    );
  }
}

// ─── Cancelled State ─────────────────────────────────────────────────────────
class _SosCancelledView extends StatelessWidget {
  const _SosCancelledView();
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 80).animate().scale(),
        const SizedBox(height: 16),
        Text('تم إلغاء التنبيه', style: AppTextStyles.headlineLarge.copyWith(color: AppColors.success)),
      ],
    );
  }
}

// ─── Failed State ────────────────────────────────────────────────────────────
class _SosFailedView extends StatelessWidget {
  final VoidCallback onRetry;
  const _SosFailedView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error_rounded, color: AppColors.warning, size: 80),
        const SizedBox(height: 16),
        Text('تعذر الاتصال بالإنترنت', style: AppTextStyles.headlineLarge.copyWith(color: AppColors.warning)),
        const SizedBox(height: 8),
        Text('تم إرسال رسالة SMS كبديل', style: AppTextStyles.bodyMedium),
        const SizedBox(height: 32),
        ElevatedButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
      ],
    );
  }
}
