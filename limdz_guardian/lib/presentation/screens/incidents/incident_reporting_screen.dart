import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../widgets/common/glass_card.dart';

class IncidentReportingScreen extends StatefulWidget {
  const IncidentReportingScreen({super.key});

  @override
  State<IncidentReportingScreen> createState() =>
      _IncidentReportingScreenState();
}

class _IncidentReportingScreenState extends State<IncidentReportingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<_Incident> _incidents = [
    _Incident(
      id: 'INC-001',
      type: 'accident',
      title: 'حادث مروري',
      location: 'طريق الحراش، الجزائر',
      time: 'منذ 20 دقيقة',
      status: 'pending',
      verifiedCount: 3,
      reporterName: 'م. علي',
    ),
    _Incident(
      id: 'INC-002',
      type: 'fire',
      title: 'حريق في مستودع',
      location: 'المنطقة الصناعية رويبة',
      time: 'منذ 45 دقيقة',
      status: 'verified',
      verifiedCount: 12,
      reporterName: 'م. كريم',
    ),
    _Incident(
      id: 'INC-003',
      type: 'harassment',
      title: 'تحرش في الشارع',
      location: 'شارع ديدوش مراد',
      time: 'منذ ساعة',
      status: 'resolved',
      verifiedCount: 5,
      reporterName: 'مجهول',
    ),
    _Incident(
      id: 'INC-004',
      type: 'theft',
      title: 'سرقة حقيبة',
      location: 'محطة المترو أول ماي',
      time: 'منذ ساعتين',
      status: 'pending',
      verifiedCount: 1,
      reporterName: 'م. سارة',
    ),
  ];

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
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildIncidentsList(),
                  _buildNewReportForm(),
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
          Text('البلاغات المجتمعية', style: AppTextStyles.headlineMedium),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.danger.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppConstants.radiusFull),
              border: Border.all(color: AppColors.danger.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 7, height: 7,
                  decoration: const BoxDecoration(
                      color: AppColors.danger, shape: BoxShape.circle),
                ),
                const SizedBox(width: 5),
                Text('${_incidents.length} بلاغات',
                    style: AppTextStyles.labelSmall
                        .copyWith(color: AppColors.danger)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: AppColors.border),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.black,
        unselectedLabelColor: AppColors.textMuted,
        labelStyle: AppTextStyles.labelMedium,
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(text: 'البلاغات'),
          Tab(text: 'إبلاغ جديد'),
        ],
      ),
    );
  }

  // ─── Incidents List ────────────────────────────────────────────────────────
  Widget _buildIncidentsList() {
    return Column(
      children: [
        // Filter chips
        _FilterRow(),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            physics: const BouncingScrollPhysics(),
            itemCount: _incidents.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              return _IncidentCard(incident: _incidents[i])
                  .animate(delay: Duration(milliseconds: i * 80))
                  .fadeIn(duration: 400.ms)
                  .slideY(begin: 0.05, end: 0);
            },
          ),
        ),
      ],
    );
  }

  // ─── New Report Form ───────────────────────────────────────────────────────
  Widget _buildNewReportForm() {
    return _NewReportForm(
      onSubmit: (type, title, desc) {
        setState(() {
          _incidents.insert(
            0,
            _Incident(
              id: 'INC-${_incidents.length + 1}',
              type: type,
              title: title,
              location: 'موقعك الحالي',
              time: 'الآن',
              status: 'pending',
              verifiedCount: 0,
              reporterName: 'أنت',
            ),
          );
        });
        _tabController.animateTo(0);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم إرسال البلاغ بنجاح ✅',
                textDirection: TextDirection.rtl,
                style: AppTextStyles.bodyMedium),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      },
    );
  }
}

// ─── Filter Row ───────────────────────────────────────────────────────────────
class _FilterRow extends StatefulWidget {
  @override
  State<_FilterRow> createState() => _FilterRowState();
}

class _FilterRowState extends State<_FilterRow> {
  String _selected = 'الكل';
  static const _filters = ['الكل', 'حريق', 'حادث', 'سرقة', 'تحرش', 'كارثة'];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filters.length,
        itemBuilder: (_, i) {
          final f = _filters[i];
          final sel = f == _selected;
          return GestureDetector(
            onTap: () => setState(() => _selected = f),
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
}

// ─── Incident Card ────────────────────────────────────────────────────────────
class _IncidentCard extends StatelessWidget {
  final _Incident incident;
  const _IncidentCard({required this.incident});

  static const _typeConfig = {
    'fire': (icon: Icons.local_fire_department_rounded, color: Color(0xFFFF5722), label: 'حريق'),
    'accident': (icon: Icons.car_crash_rounded, color: AppColors.warning, label: 'حادث'),
    'theft': (icon: Icons.no_backpack_rounded, color: Color(0xFF9C27B0), label: 'سرقة'),
    'harassment': (icon: Icons.warning_rounded, color: AppColors.accent, label: 'تحرش'),
    'violence': (icon: Icons.dangerous_rounded, color: AppColors.danger, label: 'عنف'),
    'natural_disaster': (icon: Icons.thunderstorm_rounded, color: Color(0xFF607D8B), label: 'كارثة'),
  };

  static const _statusConfig = {
    'pending': (color: AppColors.warning, label: 'قيد الانتظار'),
    'verified': (color: AppColors.success, label: 'تم التحقق'),
    'resolved': (color: AppColors.textMuted, label: 'تم الحل'),
  };

  @override
  Widget build(BuildContext context) {
    final cfg = _typeConfig[incident.type] ??
        (icon: Icons.report_rounded, color: AppColors.textMuted, label: 'بلاغ');
    final statusCfg = _statusConfig[incident.status] ??
        (color: AppColors.textMuted, label: '');

    return GlassCard(
      borderColor: cfg.color.withOpacity(0.3),
      onTap: () => _showDetail(context, cfg, statusCfg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Header row
          Row(
            children: [
              // Verify button
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGlow,
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusFull),
                    border: Border.all(
                        color: AppColors.primary.withOpacity(0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.thumb_up_rounded,
                          color: AppColors.primary, size: 13),
                      const SizedBox(width: 4),
                      Text('${incident.verifiedCount}',
                          style: AppTextStyles.labelSmall
                              .copyWith(color: AppColors.primary)),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              // Status
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusCfg.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                ),
                child: Text(statusCfg.label,
                    style: AppTextStyles.labelSmall
                        .copyWith(color: statusCfg.color)),
              ),
              const SizedBox(width: 8),
              // Type icon
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cfg.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
                child: Icon(cfg.icon, color: cfg.color, size: 22),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Title
          Text(incident.title,
              style: AppTextStyles.headlineSmall,
              textDirection: TextDirection.rtl),

          const SizedBox(height: 8),

          // Location & time
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(incident.time, style: AppTextStyles.labelSmall),
              const SizedBox(width: 12),
              Text(incident.location,
                  style: AppTextStyles.bodySmall,
                  textDirection: TextDirection.rtl),
              const SizedBox(width: 4),
              const Icon(Icons.location_on_rounded,
                  color: AppColors.textMuted, size: 13),
            ],
          ),

          const SizedBox(height: 8),

          // Reporter
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(incident.reporterName,
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.primary)),
              const SizedBox(width: 4),
              Text('أبلغ بواسطة:', style: AppTextStyles.labelSmall),
            ],
          ),
        ],
      ),
    );
  }

  void _showDetail(BuildContext context, dynamic cfg, dynamic statusCfg) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _IncidentDetailSheet(
        incident: incident,
        cfg: cfg,
        statusCfg: statusCfg,
      ),
    );
  }
}

// ─── Incident Detail Sheet ────────────────────────────────────────────────────
class _IncidentDetailSheet extends StatelessWidget {
  final _Incident incident;
  final dynamic cfg;
  final dynamic statusCfg;

  const _IncidentDetailSheet({
    required this.incident,
    required this.cfg,
    required this.statusCfg,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (_, ctrl) {
        return ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(24),
          children: [
            // Handle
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

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(incident.title, style: AppTextStyles.headlineLarge),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cfg.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(AppConstants.radiusL),
                  ),
                  child: Icon(cfg.icon, color: cfg.color, size: 28),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _DetailRow(icon: Icons.location_on_rounded,
                label: 'الموقع', value: incident.location),
            _DetailRow(icon: Icons.access_time_rounded,
                label: 'الوقت', value: incident.time),
            _DetailRow(icon: Icons.person_rounded,
                label: 'المبلّغ', value: incident.reporterName),
            _DetailRow(
              icon: Icons.tag_rounded,
              label: 'رقم البلاغ',
              value: incident.id,
              valueColor: AppColors.primary,
            ),

            const SizedBox(height: 20),

            // Status
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: statusCfg.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusL),
                border: Border.all(color: statusCfg.color.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(statusCfg.label,
                      style: AppTextStyles.titleMedium
                          .copyWith(color: statusCfg.color)),
                  const SizedBox(width: 8),
                  Icon(Icons.info_outline_rounded,
                      color: statusCfg.color, size: 18),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.share_rounded),
                    label: const Text('مشاركة'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.thumb_up_rounded, size: 18),
                    label: Text('تأكيد (${incident.verifiedCount})'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color? valueColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(value,
              style: AppTextStyles.bodyMedium.copyWith(
                color: valueColor ?? AppColors.textPrimary,
              ),
              textDirection: TextDirection.rtl),
          const SizedBox(width: 8),
          Text(label, style: AppTextStyles.labelSmall),
          const SizedBox(width: 8),
          Icon(icon, color: AppColors.textMuted, size: 16),
        ],
      ),
    );
  }
}

// ─── New Report Form ──────────────────────────────────────────────────────────
class _NewReportForm extends StatefulWidget {
  final Function(String type, String title, String desc) onSubmit;
  const _NewReportForm({required this.onSubmit});

  @override
  State<_NewReportForm> createState() => _NewReportFormState();
}

class _NewReportFormState extends State<_NewReportForm> {
  String? _selectedType;
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _isAnonymous = false;
  bool _isLoading = false;

  static const _types = [
    (value: 'fire', labelAr: 'حريق', icon: Icons.local_fire_department_rounded, color: Color(0xFFFF5722)),
    (value: 'accident', labelAr: 'حادث', icon: Icons.car_crash_rounded, color: AppColors.warning),
    (value: 'theft', labelAr: 'سرقة', icon: Icons.no_backpack_rounded, color: Color(0xFF9C27B0)),
    (value: 'harassment', labelAr: 'تحرش', icon: Icons.warning_rounded, color: AppColors.accent),
    (value: 'violence', labelAr: 'عنف', icon: Icons.dangerous_rounded, color: AppColors.danger),
    (value: 'natural_disaster', labelAr: 'كارثة', icon: Icons.thunderstorm_rounded, color: Color(0xFF607D8B)),
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedType == null || _titleCtrl.text.trim().isEmpty) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    widget.onSubmit(_selectedType!, _titleCtrl.text.trim(), _descCtrl.text.trim());
    _titleCtrl.clear();
    _descCtrl.clear();
    setState(() {
      _isLoading = false;
      _selectedType = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const SizedBox(height: 4),

          // Incident type
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('نوع الحادثة',
                    style: AppTextStyles.titleLarge,
                    textDirection: TextDirection.rtl),
                const SizedBox(height: 14),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.1,
                  children: _types.map((t) {
                    final sel = _selectedType == t.value;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedType = t.value),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: sel
                              ? t.color.withOpacity(0.15)
                              : AppColors.bgCardAlt,
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusL),
                          border: Border.all(
                            color: sel
                                ? t.color
                                : AppColors.border,
                            width: sel ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(t.icon,
                                color: sel ? t.color : AppColors.textMuted,
                                size: 26),
                            const SizedBox(height: 6),
                            Text(t.labelAr,
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: sel ? t.color : AppColors.textMuted,
                                )),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 400.ms),

          const SizedBox(height: 14),

          // Title
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('عنوان البلاغ',
                    style: AppTextStyles.titleLarge,
                    textDirection: TextDirection.rtl),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _titleCtrl,
                  textDirection: TextDirection.rtl,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'وصف مختصر للحادثة...',
                    hintStyle: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textMuted),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusL),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusL),
                      borderSide: const BorderSide(
                          color: AppColors.primary, width: 2),
                    ),
                    filled: true,
                    fillColor: AppColors.bgCardAlt,
                  ),
                ),
              ],
            ),
          ).animate(delay: 100.ms).fadeIn(),

          const SizedBox(height: 14),

          // Description
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('التفاصيل (اختياري)',
                    style: AppTextStyles.titleLarge,
                    textDirection: TextDirection.rtl),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _descCtrl,
                  textDirection: TextDirection.rtl,
                  maxLines: 4,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'أضف تفاصيل إضافية تساعد في التعامل مع الحادثة...',
                    hintStyle: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textMuted),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusL),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusL),
                      borderSide: const BorderSide(
                          color: AppColors.primary, width: 2),
                    ),
                    filled: true,
                    fillColor: AppColors.bgCardAlt,
                  ),
                ),
              ],
            ),
          ).animate(delay: 150.ms).fadeIn(),

          const SizedBox(height: 14),

          // Media + Anonymous
          GlassCard(
            child: Column(
              children: [
                // Media buttons
                Row(
                  children: [
                    Expanded(
                      child: _MediaBtn(
                        icon: Icons.camera_alt_rounded,
                        label: 'صورة',
                        onTap: () {},
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MediaBtn(
                        icon: Icons.mic_rounded,
                        label: 'صوت',
                        onTap: () {},
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MediaBtn(
                        icon: Icons.location_on_rounded,
                        label: 'موقع',
                        onTap: () {},
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(color: AppColors.divider),
                const SizedBox(height: 10),
                // Anonymous toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Switch(
                      value: _isAnonymous,
                      onChanged: (v) => setState(() => _isAnonymous = v),
                      activeColor: AppColors.primary,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('إبلاغ مجهول',
                            style: AppTextStyles.titleMedium,
                            textDirection: TextDirection.rtl),
                        Text('لن يظهر اسمك للآخرين',
                            style: AppTextStyles.bodySmall,
                            textDirection: TextDirection.rtl),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ).animate(delay: 200.ms).fadeIn(),

          const SizedBox(height: 20),

          // Submit button
          GestureDetector(
            onTap: (_selectedType != null && !_isLoading) ? _submit : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                gradient: (_selectedType != null)
                    ? AppColors.primaryGradient
                    : const LinearGradient(
                        colors: [AppColors.surfaceLight, AppColors.surfaceLight]),
                borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                boxShadow: (_selectedType != null)
                    ? [BoxShadow(color: AppColors.shadowGreen, blurRadius: 20)]
                    : null,
              ),
              child: Center(
                child: _isLoading
                    ? const SizedBox(
                        width: 22, height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.black, strokeWidth: 2.5))
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.send_rounded,
                              color: _selectedType != null
                                  ? Colors.black
                                  : AppColors.textMuted,
                              size: 18),
                          const SizedBox(width: 8),
                          Text('إرسال البلاغ',
                              style: AppTextStyles.titleLarge.copyWith(
                                color: _selectedType != null
                                    ? Colors.black
                                    : AppColors.textMuted,
                              )),
                        ],
                      ),
              ),
            ),
          ).animate(delay: 300.ms).fadeIn(),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _MediaBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _MediaBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textMuted;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: c.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          border: Border.all(color: c.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: c, size: 22),
            const SizedBox(height: 5),
            Text(label, style: AppTextStyles.labelSmall.copyWith(color: c)),
          ],
        ),
      ),
    );
  }
}

// ─── Data Models ──────────────────────────────────────────────────────────────
class _Incident {
  final String id, type, title, location, time, status, reporterName;
  final int verifiedCount;

  const _Incident({
    required this.id,
    required this.type,
    required this.title,
    required this.location,
    required this.time,
    required this.status,
    required this.verifiedCount,
    required this.reporterName,
  });
}
