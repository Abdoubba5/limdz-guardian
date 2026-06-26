import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../widgets/common/glass_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Notification settings
  bool _notifSos = true;
  bool _notifFamily = true;
  bool _notifAlerts = true;
  bool _notifBroadcast = false;

  // Security
  bool _biometric = false;
  bool _pinEnabled = false;
  bool _autoLock = true;

  // Privacy
  bool _dataEncryption = true;
  bool _cloudBackup = true;
  bool _locationHistory = false;

  // Preferences
  String _language = 'ar';
  String _theme = 'dark';
  int _sosCountdown = 5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                physics: const BouncingScrollPhysics(),
                children: [
                  const SizedBox(height: 8),
                  _buildProfile(),
                  _buildSection('اللغة والمظهر', Icons.palette_rounded,
                      AppColors.primary, _buildAppearance()),
                  _buildSection('الإشعارات', Icons.notifications_rounded,
                      AppColors.warning, _buildNotifications()),
                  _buildSection('الأمان والخصوصية', Icons.security_rounded,
                      AppColors.danger, _buildSecurity()),
                  _buildSection('الخصوصية', Icons.privacy_tip_rounded,
                      AppColors.info, _buildPrivacy()),
                  _buildSection('إعدادات SOS', Icons.sos_rounded,
                      AppColors.accent, _buildSosSettings()),
                  _buildSection('حول التطبيق', Icons.info_outline_rounded,
                      AppColors.textMuted, _buildAbout()),
                  const SizedBox(height: 20),
                  _buildLogoutBtn(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.arrow_back_ios_rounded,
                  color: AppColors.textPrimary, size: 18),
            ),
          ),
          const Spacer(),
          Text('الإعدادات', style: AppTextStyles.headlineMedium),
          const Spacer(),
          const SizedBox(width: 42),
        ],
      ),
    );
  }

  Widget _buildProfile() {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('عبد الإله سيدالي',
                  style: AppTextStyles.headlineSmall,
                  textDirection: TextDirection.rtl),
              const SizedBox(height: 4),
              Text('+213 550 000 000',
                  style: AppTextStyles.bodySmall.copyWith(fontFamily: 'Inter'),
                  textDirection: TextDirection.ltr),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryGlow,
                  borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                ),
                child: Text('وضع عادي',
                    style: AppTextStyles.labelSmall
                        .copyWith(color: AppColors.primary)),
              ),
            ],
          ),
          const Spacer(),
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: AppColors.shadowGreen, blurRadius: 16)],
            ),
            child: const Icon(Icons.person_rounded,
                color: Colors.black, size: 28),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildSection(String title, IconData icon, Color color, Widget content) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(title,
                  style: AppTextStyles.titleLarge.copyWith(color: color),
                  textDirection: TextDirection.rtl),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
            ],
          ),
        ),
        GlassCard(
          padding: EdgeInsets.zero,
          child: content,
        ),
        const SizedBox(height: 8),
      ],
    ).animate().fadeIn(duration: 400.ms);
  }

  // ─── Appearance ────────────────────────────────────────────────────────────
  Widget _buildAppearance() {
    return Column(
      children: [
        _SegmentedRow(
          label: 'اللغة',
          icon: Icons.language_rounded,
          options: const [
            (value: 'ar', label: 'العربية'),
            (value: 'fr', label: 'Français'),
            (value: 'en', label: 'English'),
          ],
          selected: _language,
          onChanged: (v) => setState(() => _language = v),
        ),
        const Divider(color: AppColors.divider, height: 1),
        _SegmentedRow(
          label: 'المظهر',
          icon: Icons.dark_mode_rounded,
          options: const [
            (value: 'dark', label: 'داكن'),
            (value: 'light', label: 'فاتح'),
            (value: 'system', label: 'تلقائي'),
          ],
          selected: _theme,
          onChanged: (v) => setState(() => _theme = v),
        ),
      ],
    );
  }

  // ─── Notifications ─────────────────────────────────────────────────────────
  Widget _buildNotifications() {
    return Column(
      children: [
        _SwitchRow(
          label: 'إشعارات SOS',
          subtitle: 'عند تفعيل طوارئ أحد أفراد العائلة',
          icon: Icons.sos_rounded,
          color: AppColors.danger,
          value: _notifSos,
          onChanged: (v) => setState(() => _notifSos = v),
        ),
        const Divider(color: AppColors.divider, height: 1),
        _SwitchRow(
          label: 'إشعارات العائلة',
          subtitle: 'وصول وخروج من المناطق',
          icon: Icons.people_rounded,
          color: AppColors.primary,
          value: _notifFamily,
          onChanged: (v) => setState(() => _notifFamily = v),
        ),
        const Divider(color: AppColors.divider, height: 1),
        _SwitchRow(
          label: 'تنبيهات الأمان',
          subtitle: 'الحوادث القريبة منك',
          icon: Icons.warning_rounded,
          color: AppColors.warning,
          value: _notifAlerts,
          onChanged: (v) => setState(() => _notifAlerts = v),
        ),
        const Divider(color: AppColors.divider, height: 1),
        _SwitchRow(
          label: 'إشعارات البث',
          subtitle: 'من إدارة التطبيق',
          icon: Icons.campaign_rounded,
          color: AppColors.info,
          value: _notifBroadcast,
          onChanged: (v) => setState(() => _notifBroadcast = v),
        ),
      ],
    );
  }

  // ─── Security ──────────────────────────────────────────────────────────────
  Widget _buildSecurity() {
    return Column(
      children: [
        _SwitchRow(
          label: 'بصمة الإصبع / الوجه',
          subtitle: 'تأمين التطبيق ببيومترك',
          icon: Icons.fingerprint_rounded,
          color: AppColors.primary,
          value: _biometric,
          onChanged: (v) => setState(() => _biometric = v),
        ),
        const Divider(color: AppColors.divider, height: 1),
        _SwitchRow(
          label: 'رمز PIN',
          subtitle: '4 أرقام لتأمين التطبيق',
          icon: Icons.pin_rounded,
          color: AppColors.warning,
          value: _pinEnabled,
          onChanged: (v) {
            if (v) _showPinSetup();
            setState(() => _pinEnabled = v);
          },
        ),
        const Divider(color: AppColors.divider, height: 1),
        _SwitchRow(
          label: 'قفل تلقائي',
          subtitle: 'بعد دقيقتين من عدم الاستخدام',
          icon: Icons.lock_clock_rounded,
          color: AppColors.info,
          value: _autoLock,
          onChanged: (v) => setState(() => _autoLock = v),
        ),
        const Divider(color: AppColors.divider, height: 1),
        _TapRow(
          label: 'تغيير كلمة المرور',
          icon: Icons.key_rounded,
          color: AppColors.textMuted,
          onTap: () {},
        ),
      ],
    );
  }

  // ─── Privacy ───────────────────────────────────────────────────────────────
  Widget _buildPrivacy() {
    return Column(
      children: [
        _SwitchRow(
          label: 'تشفير البيانات',
          subtitle: 'AES-256 لحماية بياناتك',
          icon: Icons.enhanced_encryption_rounded,
          color: AppColors.success,
          value: _dataEncryption,
          onChanged: (v) => setState(() => _dataEncryption = v),
        ),
        const Divider(color: AppColors.divider, height: 1),
        _SwitchRow(
          label: 'النسخ الاحتياطي السحابي',
          subtitle: 'حفظ تلقائي على Supabase',
          icon: Icons.cloud_rounded,
          color: AppColors.info,
          value: _cloudBackup,
          onChanged: (v) => setState(() => _cloudBackup = v),
        ),
        const Divider(color: AppColors.divider, height: 1),
        _SwitchRow(
          label: 'سجل المواقع',
          subtitle: 'تتبع تاريخ تنقلاتك',
          icon: Icons.history_rounded,
          color: AppColors.warning,
          value: _locationHistory,
          onChanged: (v) => setState(() => _locationHistory = v),
        ),
        const Divider(color: AppColors.divider, height: 1),
        _TapRow(
          label: 'حذف جميع البيانات',
          icon: Icons.delete_forever_rounded,
          color: AppColors.danger,
          onTap: () => _showDeleteConfirm(),
        ),
      ],
    );
  }

  // ─── SOS Settings ──────────────────────────────────────────────────────────
  Widget _buildSosSettings() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('$_sosCountdown ثوانٍ',
                      style: AppTextStyles.titleLarge
                          .copyWith(color: AppColors.primary)),
                  Row(
                    children: [
                      Text('مهلة الإلغاء',
                          style: AppTextStyles.titleMedium,
                          textDirection: TextDirection.rtl),
                      const SizedBox(width: 8),
                      const Icon(Icons.timer_rounded,
                          color: AppColors.accent, size: 18),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: AppColors.primary,
                  inactiveTrackColor: AppColors.border,
                  thumbColor: AppColors.primary,
                  overlayColor: AppColors.primaryGlow,
                  trackHeight: 4,
                ),
                child: Slider(
                  value: _sosCountdown.toDouble(),
                  min: 3,
                  max: 10,
                  divisions: 7,
                  onChanged: (v) =>
                      setState(() => _sosCountdown = v.round()),
                ),
              ),
              Text('المدة التي تنتظرها قبل إرسال SOS تلقائياً',
                  style: AppTextStyles.bodySmall,
                  textDirection: TextDirection.rtl),
            ],
          ),
        ),
        const Divider(color: AppColors.divider, height: 1),
        _TapRow(
          label: 'تغيير وضع الحماية',
          icon: Icons.shield_rounded,
          color: AppColors.primary,
          onTap: () {},
        ),
      ],
    );
  }

  // ─── About ─────────────────────────────────────────────────────────────────
  Widget _buildAbout() {
    return Column(
      children: [
        _InfoRow(label: 'الإصدار', value: AppConstants.version),
        const Divider(color: AppColors.divider, height: 1),
        _InfoRow(label: 'المطور الأول', value: AppConstants.developer1),
        const Divider(color: AppColors.divider, height: 1),
        _InfoRow(label: 'المطور الثاني', value: AppConstants.developer2),
        const Divider(color: AppColors.divider, height: 1),
        _TapRow(
          label: 'سياسة الخصوصية',
          icon: Icons.description_rounded,
          color: AppColors.textMuted,
          onTap: () {},
        ),
        const Divider(color: AppColors.divider, height: 1),
        _TapRow(
          label: 'شروط الاستخدام',
          icon: Icons.gavel_rounded,
          color: AppColors.textMuted,
          onTap: () {},
        ),
        const Divider(color: AppColors.divider, height: 1),
        _TapRow(
          label: 'تقييم التطبيق',
          icon: Icons.star_rounded,
          color: AppColors.warning,
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildLogoutBtn() {
    return GestureDetector(
      onTap: () => _showLogoutConfirm(),
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.danger.withOpacity(0.08),
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          border: Border.all(color: AppColors.danger.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout_rounded, color: AppColors.danger, size: 20),
            const SizedBox(width: 8),
            Text('تسجيل الخروج',
                style: AppTextStyles.titleMedium
                    .copyWith(color: AppColors.danger)),
          ],
        ),
      ),
    ).animate().fadeIn();
  }

  void _showPinSetup() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.glassBorder),
        ),
        title: Text('إعداد رمز PIN',
            style: AppTextStyles.headlineSmall,
            textDirection: TextDirection.rtl),
        content: Text('سيتم طلب هذا الرمز عند فتح التطبيق',
            style: AppTextStyles.bodyMedium,
            textDirection: TextDirection.rtl),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء',
                style: AppTextStyles.labelLarge
                    .copyWith(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('متابعة',
                style: AppTextStyles.labelLarge
                    .copyWith(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirm() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.glassBorderAccent),
        ),
        title: Text('حذف جميع البيانات',
            style: AppTextStyles.headlineSmall.copyWith(color: AppColors.danger),
            textDirection: TextDirection.rtl),
        content: Text(
            'سيتم حذف جميع بياناتك نهائياً بما فيها البطاقة الطبية وجهات الاتصال وسجل الحوادث.',
            style: AppTextStyles.bodyMedium,
            textDirection: TextDirection.rtl),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء',
                style: AppTextStyles.labelLarge
                    .copyWith(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('حذف',
                style: AppTextStyles.labelLarge
                    .copyWith(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirm() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.glassBorder),
        ),
        title: Text('تسجيل الخروج',
            style: AppTextStyles.headlineSmall,
            textDirection: TextDirection.rtl),
        content: Text('هل تريد تسجيل الخروج من الحساب؟',
            style: AppTextStyles.bodyMedium,
            textDirection: TextDirection.rtl),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء',
                style: AppTextStyles.labelLarge
                    .copyWith(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('خروج',
                style: AppTextStyles.labelLarge
                    .copyWith(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}

// ─── Reusable Rows ────────────────────────────────────────────────────────────
class _SwitchRow extends StatelessWidget {
  final String label, subtitle;
  final IconData icon;
  final Color color;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Switch(value: value, onChanged: onChanged, activeColor: AppColors.primary),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(label, style: AppTextStyles.titleMedium,
                  textDirection: TextDirection.rtl),
              Text(subtitle, style: AppTextStyles.bodySmall,
                  textDirection: TextDirection.rtl),
            ],
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
        ],
      ),
    );
  }
}

class _TapRow extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _TapRow({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            const Icon(Icons.chevron_left_rounded,
                color: AppColors.textMuted, size: 20),
            const Spacer(),
            Text(label, style: AppTextStyles.titleMedium,
                textDirection: TextDirection.rtl),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 16),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(value,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textMuted)),
          Text(label, style: AppTextStyles.titleMedium,
              textDirection: TextDirection.rtl),
        ],
      ),
    );
  }
}

class _SegmentedRow extends StatelessWidget {
  final String label;
  final IconData icon;
  final List<({String value, String label})> options;
  final String selected;
  final ValueChanged<String> onChanged;

  const _SegmentedRow({
    required this.label,
    required this.icon,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Row(
            children: options.map((o) {
              final sel = o.value == selected;
              return GestureDetector(
                onTap: () => onChanged(o.value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  margin: const EdgeInsets.only(left: 6),
                  decoration: BoxDecoration(
                    color: sel ? AppColors.primary : AppColors.bgCardAlt,
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusFull),
                    border: Border.all(
                      color: sel ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Text(o.label,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: sel ? Colors.black : AppColors.textMuted,
                      )),
                ),
              );
            }).toList(),
          ),
          const Spacer(),
          Text(label, style: AppTextStyles.titleMedium,
              textDirection: TextDirection.rtl),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 16),
          ),
        ],
      ),
    );
  }
}
