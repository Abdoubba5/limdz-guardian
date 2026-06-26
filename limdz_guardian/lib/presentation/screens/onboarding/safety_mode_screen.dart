import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../widgets/common/glass_card.dart';

class SafetyModeScreen extends StatefulWidget {
  final VoidCallback onDone;
  const SafetyModeScreen({super.key, required this.onDone});

  @override
  State<SafetyModeScreen> createState() => _SafetyModeScreenState();
}

class _SafetyModeScreenState extends State<SafetyModeScreen> {
  String _selected = AppConstants.modeDefault;

  static const _modes = [
    _ModeData(
      value: 'default',
      labelAr: 'الوضع العادي',
      descAr: 'حماية شاملة لجميع المستخدمين',
      icon: Icons.shield_rounded,
      color: AppColors.primary,
    ),
    _ModeData(
      value: 'women',
      labelAr: 'وضع المرأة',
      descAr: 'تنبيهات مخصصة وجهات اتصال أولوية للمرأة',
      icon: Icons.woman_rounded,
      color: Color(0xFFE91E8C),
    ),
    _ModeData(
      value: 'children',
      labelAr: 'وضع الأطفال',
      descAr: 'تتبع مستمر وتنبيهات فورية للوالدين',
      icon: Icons.child_care_rounded,
      color: Color(0xFF29B6F6),
    ),
    _ModeData(
      value: 'elderly',
      labelAr: 'كبار السن',
      descAr: 'واجهة مبسطة وزر SOS بارز',
      icon: Icons.elderly_rounded,
      color: AppColors.warning,
    ),
    _ModeData(
      value: 'traveler',
      labelAr: 'المسافر',
      descAr: 'تنبيهات المناطق وتتبع المسار',
      icon: Icons.flight_rounded,
      color: Color(0xFF7C4DFF),
    ),
    _ModeData(
      value: 'student',
      labelAr: 'الطالب',
      descAr: 'مناطق آمنة ومشاركة موقع الجامعة',
      icon: Icons.school_rounded,
      color: Color(0xFF00BCD4),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 32),

              // ─── Header ─────────────────────────────────────────────────────
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryGlow,
                      border: Border.all(
                          color: AppColors.primary.withOpacity(0.4), width: 2),
                      boxShadow: [
                        BoxShadow(
                            color: AppColors.shadowGreen, blurRadius: 30)
                      ],
                    ),
                    child: const Icon(Icons.tune_rounded,
                        color: AppColors.primary, size: 36),
                  ).animate().scale(curve: Curves.elasticOut),
                  const SizedBox(height: 20),
                  Text(
                    'اختر وضع الحماية',
                    style: AppTextStyles.displaySmall,
                    textDirection: TextDirection.rtl,
                  ).animate(delay: 150.ms).fadeIn(),
                  const SizedBox(height: 8),
                  Text(
                    'سيتكيف التطبيق مع احتياجاتك\nيمكنك تغييره في أي وقت',
                    style: AppTextStyles.bodyMedium,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                  ).animate(delay: 200.ms).fadeIn(),
                ],
              ),

              const SizedBox(height: 28),

              // ─── Modes Grid ──────────────────────────────────────────────────
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.15,
                  ),
                  itemCount: _modes.length,
                  itemBuilder: (_, i) {
                    final m = _modes[i];
                    final isSelected = _selected == m.value;
                    return _ModeTile(
                      data: m,
                      isSelected: isSelected,
                      onTap: () => setState(() => _selected = m.value),
                    )
                        .animate(delay: Duration(milliseconds: 100 + i * 80))
                        .fadeIn(duration: 400.ms)
                        .slideY(begin: 0.1, end: 0);
                  },
                ),
              ),

              const SizedBox(height: 20),

              // ─── Confirm Button ──────────────────────────────────────────────
              GestureDetector(
                onTap: widget.onDone,
                child: Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusFull),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.shadowGreen, blurRadius: 24)
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'ابدأ الحماية',
                      style: AppTextStyles.titleLarge
                          .copyWith(color: Colors.black),
                    ),
                  ),
                ),
              ).animate(delay: 700.ms).fadeIn(),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeData {
  final String value, labelAr, descAr;
  final IconData icon;
  final Color color;
  const _ModeData({
    required this.value,
    required this.labelAr,
    required this.descAr,
    required this.icon,
    required this.color,
  });
}

class _ModeTile extends StatelessWidget {
  final _ModeData data;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeTile({
    required this.data,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? data.color.withOpacity(0.14)
              : AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppConstants.radiusXL),
          border: Border.all(
            color: isSelected
                ? data.color.withOpacity(0.7)
                : AppColors.border,
            width: isSelected ? 1.8 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: data.color.withOpacity(0.2),
                    blurRadius: 20,
                    spreadRadius: 2,
                  )
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Checkmark
                AnimatedOpacity(
                  opacity: isSelected ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: data.color,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_rounded,
                        color: Colors.black, size: 14),
                  ),
                ),
                // Icon
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: data.color.withOpacity(0.15),
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusM),
                  ),
                  child: Icon(data.icon, color: data.color, size: 26),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              data.labelAr,
              style: AppTextStyles.titleMedium.copyWith(
                color: isSelected ? data.color : AppColors.textPrimary,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 4),
            Text(
              data.descAr,
              style: AppTextStyles.bodySmall,
              textDirection: TextDirection.rtl,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
