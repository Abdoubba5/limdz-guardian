import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_text_styles.dart';
import '../common/glass_card.dart';

// ─── Safety Score Card ────────────────────────────────────────────────────────
class SafetyScoreCard extends StatelessWidget {
  const SafetyScoreCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          // Score circle
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
              boxShadow: [BoxShadow(color: AppColors.shadowGreen, blurRadius: 20, spreadRadius: 2)],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('94', style: AppTextStyles.safetyScore.copyWith(fontSize: 26)),
                Text('%', style: AppTextStyles.labelSmall.copyWith(color: Colors.black54)),
              ],
            ),
          ),
          const SizedBox(width: AppConstants.spacingL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('درجة الأمان', style: AppTextStyles.titleLarge),
                const SizedBox(height: 4),
                Text('وضعك الأمني ممتاز اليوم', style: AppTextStyles.bodySmall),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                  child: LinearProgressIndicator(
                    value: 0.94,
                    backgroundColor: AppColors.border,
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppConstants.spacingM),
          Column(
            children: [
              _ScoreStat(label: 'حوادث', value: '0', color: AppColors.success),
              const SizedBox(height: 8),
              _ScoreStat(label: 'تنبيهات', value: '2', color: AppColors.warning),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScoreStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _ScoreStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.headlineMedium.copyWith(color: color)),
        Text(label, style: AppTextStyles.labelSmall),
      ],
    );
  }
}

// ─── Emergency Numbers Bar ────────────────────────────────────────────────────
class EmergencyNumbersBar extends StatelessWidget {
  const EmergencyNumbersBar({super.key});

  static const _numbers = [
    (label: 'شرطة', number: '17', icon: Icons.local_police_rounded, color: Color(0xFF1565C0)),
    (label: 'إسعاف', number: '15', icon: Icons.local_hospital_rounded, color: Color(0xFFB71C1C)),
    (label: 'مطافئ', number: '14', icon: Icons.local_fire_department_rounded, color: Color(0xFFE65100)),
    (label: 'درك', number: '1055', icon: Icons.shield_rounded, color: Color(0xFF1B5E20)),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
          child: Row(
            children: [
              const Icon(Icons.emergency_rounded, color: AppColors.danger, size: 18),
              const SizedBox(width: 8),
              Text('أرقام الطوارئ', style: AppTextStyles.titleLarge),
            ],
          ),
        ),
        Row(
          children: _numbers.map((n) => Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: n == _numbers.last ? 0 : 8),
              child: _EmergencyNumberTile(
                label: n.label,
                number: n.number,
                icon: n.icon,
                color: n.color,
              ),
            ),
          )).toList(),
        ),
      ],
    );
  }
}

class _EmergencyNumberTile extends StatelessWidget {
  final String label, number;
  final IconData icon;
  final Color color;

  const _EmergencyNumberTile({
    required this.label,
    required this.number,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // url_launcher: tel:$number
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(number, style: AppTextStyles.emergencyNumber.copyWith(color: color, fontSize: 16)),
            Text(label, style: AppTextStyles.labelSmall),
          ],
        ),
      ),
    );
  }
}

// ─── Quick Actions Grid ───────────────────────────────────────────────────────
class QuickActionsGrid extends StatelessWidget {
  const QuickActionsGrid({super.key});

  static const _actions = [
    (label: 'مشاركة الموقع', icon: Icons.location_on_rounded, color: AppColors.primary, route: '/family'),
    (label: 'تسجيل صوتي', icon: Icons.mic_rounded, color: AppColors.warning, route: ''),
    (label: 'وضع الصمت', icon: Icons.volume_off_rounded, color: AppColors.accent, route: ''),
    (label: 'مؤقت الأمان', icon: Icons.timer_rounded, color: AppColors.info, route: ''),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
          child: Text('إجراءات سريعة', style: AppTextStyles.titleLarge),
        ),
        Row(
          children: _actions.map((a) => Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: a == _actions.last ? 0 : 10),
              child: _QuickActionTile(label: a.label, icon: a.icon, color: a.color),
            ),
          )).toList(),
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _QuickActionTile({required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 8),
          Text(label, style: AppTextStyles.labelSmall, textAlign: TextAlign.center, maxLines: 2),
        ],
      ),
    );
  }
}

// ─── Family Status Row ────────────────────────────────────────────────────────
class FamilyStatusRow extends StatelessWidget {
  const FamilyStatusRow({super.key});

  static const _members = [
    (name: 'الأم', status: 'آمنة', color: AppColors.success),
    (name: 'الأب', status: 'آمن', color: AppColors.success),
    (name: 'سارة', status: 'في المنزل', color: AppColors.primary),
    (name: 'أحمد', status: 'في العمل', color: AppColors.info),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                const Icon(Icons.people_rounded, color: AppColors.primary, size: 18),
                const SizedBox(width: 8),
                Text('حالة العائلة', style: AppTextStyles.titleLarge),
              ]),
              Text('عرض الكل', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
            ],
          ),
        ),
        SizedBox(
          height: 90,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _members.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final m = _members[i];
              return _FamilyMemberCard(name: m.name, status: m.status, color: m.color);
            },
          ),
        ),
      ],
    );
  }
}

class _FamilyMemberCard extends StatelessWidget {
  final String name, status;
  final Color color;
  const _FamilyMemberCard({required this.name, required this.status, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: color.withOpacity(0.2),
                child: Text(name[0], style: AppTextStyles.titleMedium.copyWith(color: color)),
              ),
              Positioned(
                right: 0, bottom: 0,
                child: Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle,
                    border: Border.all(color: AppColors.bgCard, width: 1.5)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(name, style: AppTextStyles.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(status, style: AppTextStyles.labelSmall.copyWith(color: color, fontSize: 9), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

// ─── Recent Incidents List ────────────────────────────────────────────────────
class RecentIncidentsList extends StatelessWidget {
  const RecentIncidentsList({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                const Icon(Icons.history_rounded, color: AppColors.textSecondary, size: 18),
                const SizedBox(width: 8),
                Text('آخر الحوادث', style: AppTextStyles.titleLarge),
              ]),
              Text('عرض الكل', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
            ],
          ),
        ),
        GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              _IncidentTile(
                type: 'حادث مروري',
                location: 'شارع الاستقلال، الجزائر العاصمة',
                time: 'منذ ٢ ساعة',
                icon: Icons.car_crash_rounded,
                color: AppColors.warning,
              ),
              const Divider(color: AppColors.divider, height: 1),
              _IncidentTile(
                type: 'تنبيه أمني',
                location: 'حي باب الزوار',
                time: 'منذ ٥ ساعات',
                icon: Icons.warning_rounded,
                color: AppColors.accent,
              ),
              const Divider(color: AppColors.divider, height: 1),
              _IncidentTile(
                type: 'حريق',
                location: 'المنطقة الصناعية رويبة',
                time: 'أمس',
                icon: Icons.local_fire_department_rounded,
                color: AppColors.danger,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _IncidentTile extends StatelessWidget {
  final String type, location, time;
  final IconData icon;
  final Color color;

  const _IncidentTile({
    required this.type,
    required this.location,
    required this.time,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(type, style: AppTextStyles.titleSmall.copyWith(color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text(location, style: AppTextStyles.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Text(time, style: AppTextStyles.labelSmall),
        ],
      ),
    );
  }
}
