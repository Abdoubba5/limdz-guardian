import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../widgets/common/glass_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filter = 'الكل';
  bool _isExporting = false;

  static const _filters = ['الكل', 'SOS', 'حوادث', 'مواقع'];

  final List<_HistoryItem> _items = [
    _HistoryItem(
      type: 'sos',
      title: 'إشارة SOS أُرسلت',
      subtitle: 'تم الإرسال لـ 3 جهات اتصال',
      location: 'حي السلام، الجزائر',
      time: 'اليوم 14:30',
      date: 'اليوم',
      status: 'resolved',
      icon: Icons.sos_rounded,
      color: AppColors.danger,
    ),
    _HistoryItem(
      type: 'incident',
      title: 'بلاغ حادث مروري',
      subtitle: 'تم التحقق من البلاغ',
      location: 'طريق الحراش',
      time: 'أمس 09:15',
      date: 'أمس',
      status: 'verified',
      icon: Icons.car_crash_rounded,
      color: AppColors.warning,
    ),
    _HistoryItem(
      type: 'location',
      title: 'مشاركة الموقع',
      subtitle: 'مع دائرة العائلة لـ 2 ساعة',
      location: 'جامعة الجزائر 1',
      time: 'أمس 08:00',
      date: 'أمس',
      status: 'completed',
      icon: Icons.share_location_rounded,
      color: AppColors.primary,
    ),
    _HistoryItem(
      type: 'sos',
      title: 'SOS صامت',
      subtitle: 'تم الإلغاء قبل الإرسال',
      location: 'المنزل',
      time: '20 يونيو',
      date: '20 يونيو',
      status: 'cancelled',
      icon: Icons.volume_off_rounded,
      color: AppColors.textMuted,
    ),
    _HistoryItem(
      type: 'incident',
      title: 'بلاغ تحرش',
      subtitle: 'بلاغ مجهول',
      location: 'شارع ديدوش مراد',
      time: '18 يونيو',
      date: '18 يونيو',
      status: 'resolved',
      icon: Icons.warning_rounded,
      color: AppColors.accent,
    ),
    _HistoryItem(
      type: 'location',
      title: 'دخول منطقة آمنة',
      subtitle: 'وصل أحمد للمنزل',
      location: 'المنزل',
      time: '17 يونيو',
      date: '17 يونيو',
      status: 'completed',
      icon: Icons.home_rounded,
      color: AppColors.success,
    ),
  ];

  List<_HistoryItem> get _filtered {
    if (_filter == 'الكل') return _items;
    final typeMap = {'SOS': 'sos', 'حوادث': 'incident', 'مواقع': 'location'};
    return _items.where((i) => i.type == typeMap[_filter]).toList();
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildStats(),
            _buildFilterBar(),
            Expanded(child: _buildTimeline()),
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
          Text('السجل والتاريخ', style: AppTextStyles.headlineMedium),
          const Spacer(),
          // Export button
          GestureDetector(
            onTap: _showExportSheet,
            child: Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: _isExporting
                  ? const Padding(
                      padding: EdgeInsets.all(10),
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppColors.primary),
                    )
                  : const Icon(Icons.download_rounded,
                      color: AppColors.textSecondary, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    final sosCnt = _items.where((i) => i.type == 'sos').length;
    final incCnt = _items.where((i) => i.type == 'incident').length;
    final locCnt = _items.where((i) => i.type == 'location').length;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(child: _StatCard(label: 'SOS',
              value: '$sosCnt', color: AppColors.danger,
              icon: Icons.sos_rounded)),
          const SizedBox(width: 10),
          Expanded(child: _StatCard(label: 'حوادث',
              value: '$incCnt', color: AppColors.warning,
              icon: Icons.report_rounded)),
          const SizedBox(width: 10),
          Expanded(child: _StatCard(label: 'مواقع',
              value: '$locCnt', color: AppColors.primary,
              icon: Icons.location_on_rounded)),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildFilterBar() {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filters.length,
        itemBuilder: (_, i) {
          final f = _filters[i];
          final sel = f == _filter;
          return GestureDetector(
            onTap: () => setState(() => _filter = f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: sel ? AppColors.primary : AppColors.bgCard,
                borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                border: Border.all(
                  color: sel ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Text(f,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: sel ? Colors.black : AppColors.textMuted,
                  )),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeline() {
    final items = _filtered;
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.history_rounded,
                color: AppColors.textMuted, size: 60),
            const SizedBox(height: 12),
            Text('لا توجد سجلات',
                style: AppTextStyles.headlineSmall,
                textDirection: TextDirection.rtl),
          ],
        ).animate().fadeIn(),
      );
    }

    // Group by date
    final Map<String, List<_HistoryItem>> grouped = {};
    for (final item in items) {
      grouped.putIfAbsent(item.date, () => []).add(item);
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      physics: const BouncingScrollPhysics(),
      itemCount: grouped.length,
      itemBuilder: (_, gi) {
        final date = grouped.keys.elementAt(gi);
        final dayItems = grouped[date]!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Date header
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(date,
                      style: AppTextStyles.labelMedium
                          .copyWith(color: AppColors.primary)),
                  const SizedBox(width: 8),
                  Container(
                    width: 6, height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
            // Items with timeline line
            ...dayItems.asMap().entries.map((e) {
              final isLast = e.key == dayItems.length - 1;
              return _TimelineItem(
                item: e.value,
                isLast: isLast,
              )
                  .animate(delay: Duration(milliseconds: e.key * 60))
                  .fadeIn(duration: 350.ms)
                  .slideX(begin: 0.05, end: 0);
            }),
          ],
        );
      },
    );
  }

  void _showExportSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _ExportSheet(
        onExport: (format) async {
          Navigator.pop(context);
          setState(() => _isExporting = true);
          await Future.delayed(const Duration(milliseconds: 1500));
          setState(() => _isExporting = false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('تم تصدير السجل كـ $format ✅',
                    textDirection: TextDirection.rtl,
                    style: AppTextStyles.bodyMedium),
                backgroundColor: AppColors.primary,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            );
          }
        },
      ),
    );
  }
}

// ─── Timeline Item ────────────────────────────────────────────────────────────
class _TimelineItem extends StatelessWidget {
  final _HistoryItem item;
  final bool isLast;

  const _TimelineItem({required this.item, required this.isLast});

  static const _statusConfig = {
    'resolved':  (color: AppColors.success, label: 'تم الحل'),
    'verified':  (color: AppColors.primary, label: 'تم التحقق'),
    'completed': (color: AppColors.info,    label: 'مكتمل'),
    'cancelled': (color: AppColors.textMuted, label: 'ملغى'),
    'pending':   (color: AppColors.warning, label: 'قيد الانتظار'),
  };

  @override
  Widget build(BuildContext context) {
    final status = _statusConfig[item.status] ??
        (color: AppColors.textMuted, label: '');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Content
          Expanded(
            child: GlassCard(
              margin: const EdgeInsets.only(bottom: 10),
              borderColor: item.color.withOpacity(0.25),
              child: Row(
                children: [
                  // Left side
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: status.color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(
                              AppConstants.radiusFull),
                        ),
                        child: Text(status.label,
                            style: AppTextStyles.labelSmall
                                .copyWith(color: status.color)),
                      ),
                      const Spacer(),
                      Text(item.time, style: AppTextStyles.labelSmall),
                    ],
                  ),
                  const Spacer(),
                  // Right side
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Text(item.title,
                              style: AppTextStyles.titleLarge,
                              textDirection: TextDirection.rtl),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: item.color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(item.icon, color: item.color, size: 18),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(item.subtitle,
                          style: AppTextStyles.bodySmall,
                          textDirection: TextDirection.rtl),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(item.location,
                              style: AppTextStyles.bodySmall,
                              textDirection: TextDirection.rtl),
                          const SizedBox(width: 3),
                          const Icon(Icons.location_on_rounded,
                              color: AppColors.textMuted, size: 11),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Timeline connector
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: 10, height: 10,
                  decoration: BoxDecoration(
                    color: item.color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: item.color.withOpacity(0.4), blurRadius: 6)
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Stat Card ────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label, value;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(value,
              style: AppTextStyles.headlineLarge.copyWith(color: color)),
          Text(label, style: AppTextStyles.labelSmall),
        ],
      ),
    );
  }
}

// ─── Export Sheet ─────────────────────────────────────────────────────────────
class _ExportSheet extends StatelessWidget {
  final ValueChanged<String> onExport;
  const _ExportSheet({required this.onExport});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('تصدير السجل',
              style: AppTextStyles.headlineSmall,
              textDirection: TextDirection.rtl),
          const SizedBox(height: 6),
          Text('اختر صيغة التصدير',
              style: AppTextStyles.bodySmall,
              textDirection: TextDirection.rtl),
          const SizedBox(height: 20),
          _ExportOption(
            icon: Icons.picture_as_pdf_rounded,
            label: 'PDF',
            subtitle: 'تقرير منسق جاهز للطباعة',
            color: AppColors.danger,
            onTap: () => onExport('PDF'),
          ),
          const SizedBox(height: 12),
          _ExportOption(
            icon: Icons.table_chart_rounded,
            label: 'Excel',
            subtitle: 'جدول بيانات قابل للتعديل',
            color: AppColors.success,
            onTap: () => onExport('Excel'),
          ),
          const SizedBox(height: 12),
          _ExportOption(
            icon: Icons.share_rounded,
            label: 'مشاركة',
            subtitle: 'إرسال عبر واتساب أو بريد',
            color: AppColors.primary,
            onTap: () => onExport('مشاركة'),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _ExportOption extends StatelessWidget {
  final IconData icon;
  final String label, subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ExportOption({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.chevron_left_rounded,
                color: AppColors.textMuted, size: 20),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(label,
                    style: AppTextStyles.titleMedium,
                    textDirection: TextDirection.rtl),
                Text(subtitle,
                    style: AppTextStyles.bodySmall,
                    textDirection: TextDirection.rtl),
              ],
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(AppConstants.radiusM),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Data Models ──────────────────────────────────────────────────────────────
class _HistoryItem {
  final String type, title, subtitle, location, time, date, status;
  final IconData icon;
  final Color color;

  const _HistoryItem({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.location,
    required this.time,
    required this.date,
    required this.status,
    required this.icon,
    required this.color,
  });
}
