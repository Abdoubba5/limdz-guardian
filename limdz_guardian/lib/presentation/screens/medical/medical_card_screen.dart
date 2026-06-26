import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../widgets/common/glass_card.dart';

class MedicalCardScreen extends StatefulWidget {
  const MedicalCardScreen({super.key});

  @override
  State<MedicalCardScreen> createState() => _MedicalCardScreenState();
}

class _MedicalCardScreenState extends State<MedicalCardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isEditing = false;

  // Mock data — will come from Supabase
  String _bloodType = 'A+';
  final List<String> _allergies = ['البنسلين', 'الفول السوداني'];
  final List<String> _diseases = ['ضغط الدم'];
  final List<String> _medications = ['أملوديبين 5mg'];
  String _doctorName = 'د. أحمد بن علي';
  String _doctorPhone = '0555123456';
  String _insurance = 'CNAS';
  String _notes = 'تحسس شديد من البنسلين — لا تعطيه أبداً';

  final String _qrData = 'limdz://medical/usr_abc123';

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
                  _buildCardView(),
                  _buildQrView(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Header ────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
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
          Text('البطاقة الطبية', style: AppTextStyles.headlineMedium),
          const Spacer(),
          GestureDetector(
            onTap: () => setState(() => _isEditing = !_isEditing),
            child: Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                color: _isEditing ? AppColors.primaryGlow : AppColors.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isEditing ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Icon(
                _isEditing ? Icons.check_rounded : Icons.edit_rounded,
                color: _isEditing ? AppColors.primary : AppColors.textSecondary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Tab Bar ───────────────────────────────────────────────────────────────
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
        labelStyle: AppTextStyles.titleMedium,
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(text: 'البطاقة الطبية'),
          Tab(text: 'رمز QR'),
        ],
      ),
    );
  }

  // ─── Card View ─────────────────────────────────────────────────────────────
  Widget _buildCardView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          // Blood type hero
          _BloodTypeCard(
            bloodType: _bloodType,
            isEditing: _isEditing,
            onChanged: (v) => setState(() => _bloodType = v),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0),

          const SizedBox(height: 14),

          // Allergies
          _MedicalSection(
            icon: Icons.warning_amber_rounded,
            iconColor: AppColors.danger,
            title: 'الحساسية',
            items: _allergies,
            isEditing: _isEditing,
            emptyText: 'لا توجد حساسية مسجلة',
            onAdd: () => _showAddDialog('حساسية', _allergies),
            onDelete: (i) => setState(() => _allergies.removeAt(i)),
          ).animate(delay: 100.ms).fadeIn(duration: 400.ms),

          const SizedBox(height: 14),

          // Chronic diseases
          _MedicalSection(
            icon: Icons.monitor_heart_rounded,
            iconColor: AppColors.warning,
            title: 'الأمراض المزمنة',
            items: _diseases,
            isEditing: _isEditing,
            emptyText: 'لا توجد أمراض مزمنة',
            onAdd: () => _showAddDialog('مرض مزمن', _diseases),
            onDelete: (i) => setState(() => _diseases.removeAt(i)),
          ).animate(delay: 150.ms).fadeIn(duration: 400.ms),

          const SizedBox(height: 14),

          // Medications
          _MedicalSection(
            icon: Icons.medication_rounded,
            iconColor: AppColors.info,
            title: 'الأدوية الحالية',
            items: _medications,
            isEditing: _isEditing,
            emptyText: 'لا توجد أدوية',
            onAdd: () => _showAddDialog('دواء', _medications),
            onDelete: (i) => setState(() => _medications.removeAt(i)),
          ).animate(delay: 200.ms).fadeIn(duration: 400.ms),

          const SizedBox(height: 14),

          // Doctor info
          _DoctorCard(
            doctorName: _doctorName,
            doctorPhone: _doctorPhone,
            insurance: _insurance,
            isEditing: _isEditing,
          ).animate(delay: 250.ms).fadeIn(duration: 400.ms),

          const SizedBox(height: 14),

          // Emergency notes
          _EmergencyNotesCard(
            notes: _notes,
            isEditing: _isEditing,
            onChanged: (v) => setState(() => _notes = v),
          ).animate(delay: 300.ms).fadeIn(duration: 400.ms),

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  // ─── QR View ───────────────────────────────────────────────────────────────
  Widget _buildQrView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 20),

          GlassCard(
            child: Column(
              children: [
                // QR code
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppConstants.radiusL),
                  ),
                  child: QrImageView(
                    data: _qrData,
                    version: QrVersions.auto,
                    size: 200,
                    backgroundColor: Colors.white,
                    errorCorrectionLevel: QrErrorCorrectLevel.H,
                  ),
                ),

                const SizedBox(height: 20),

                Text('بطاقة الطوارئ الطبية',
                    style: AppTextStyles.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  'يمكن لفرق الإسعاف مسح هذا الرمز\nللاطلاع على معلوماتك الطبية',
                  style: AppTextStyles.bodySmall,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                ),

                const SizedBox(height: 20),

                // Quick info chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _InfoChip(
                      label: 'فصيلة $_bloodType',
                      icon: Icons.bloodtype_rounded,
                      color: AppColors.danger,
                    ),
                    if (_allergies.isNotEmpty)
                      _InfoChip(
                        label: 'حساسية: ${_allergies.first}',
                        icon: Icons.warning_rounded,
                        color: AppColors.warning,
                      ),
                    if (_diseases.isNotEmpty)
                      _InfoChip(
                        label: _diseases.first,
                        icon: Icons.monitor_heart_rounded,
                        color: AppColors.info,
                      ),
                  ],
                ),
              ],
            ),
          ).animate().fadeIn(duration: 500.ms).scale(
              begin: const Offset(0.95, 0.95), curve: Curves.easeOut),

          const SizedBox(height: 20),

          // Share / Print buttons
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    // Share QR image
                  },
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusL),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.share_rounded,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 8),
                        Text('مشاركة',
                            style: AppTextStyles.titleMedium
                                .copyWith(color: AppColors.primary)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    // Download/print
                  },
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusL),
                      boxShadow: [
                        BoxShadow(
                            color: AppColors.shadowGreen, blurRadius: 16)
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.download_rounded,
                            color: Colors.black, size: 20),
                        const SizedBox(width: 8),
                        Text('تحميل',
                            style: AppTextStyles.titleMedium
                                .copyWith(color: Colors.black)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ).animate(delay: 300.ms).fadeIn(),

          const SizedBox(height: 20),

          // Warning note
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primaryGlow.withOpacity(0.5),
              borderRadius: BorderRadius.circular(AppConstants.radiusL),
              border:
                  Border.all(color: AppColors.primary.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    color: AppColors.primary, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'هذا الرمز متاح للإسعاف دون الحاجة لتسجيل دخول لضمان أسرع استجابة طبية',
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.primary),
                    textDirection: TextDirection.rtl,
                  ),
                ),
              ],
            ),
          ).animate(delay: 400.ms).fadeIn(),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  void _showAddDialog(String label, List<String> list) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusXXL),
          side: const BorderSide(color: AppColors.glassBorder),
        ),
        title: Text('إضافة $label',
            style: AppTextStyles.headlineSmall,
            textDirection: TextDirection.rtl),
        content: TextField(
          controller: ctrl,
          textDirection: TextDirection.rtl,
          autofocus: true,
          style: AppTextStyles.bodyLarge,
          decoration: InputDecoration(
            hintText: 'أدخل $label...',
            hintStyle:
                AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء',
                style:
                    AppTextStyles.labelLarge.copyWith(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                setState(() => list.add(ctrl.text.trim()));
                Navigator.pop(context);
              }
            },
            child: Text('إضافة',
                style: AppTextStyles.labelLarge
                    .copyWith(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}

// ─── Blood Type Card ──────────────────────────────────────────────────────────
class _BloodTypeCard extends StatelessWidget {
  final String bloodType;
  final bool isEditing;
  final ValueChanged<String> onChanged;

  const _BloodTypeCard({
    required this.bloodType,
    required this.isEditing,
    required this.onChanged,
  });

  static const _types = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderColor: AppColors.danger.withOpacity(0.4),
      backgroundColor: AppColors.danger.withOpacity(0.06),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.danger.withOpacity(0.15),
                  border: Border.all(
                      color: AppColors.danger.withOpacity(0.5), width: 2),
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.danger.withOpacity(0.2),
                        blurRadius: 20)
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(bloodType,
                        style: AppTextStyles.displaySmall
                            .copyWith(color: AppColors.danger)),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('فصيلة الدم',
                        style: AppTextStyles.headlineSmall,
                        textDirection: TextDirection.rtl),
                    const SizedBox(height: 6),
                    Text(
                      'معلومة حيوية في حالات الطوارئ',
                      style: AppTextStyles.bodySmall,
                      textDirection: TextDirection.rtl,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withOpacity(0.12),
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusFull),
                        border: Border.all(
                            color: AppColors.danger.withOpacity(0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.bloodtype_rounded,
                              color: AppColors.danger, size: 14),
                          const SizedBox(width: 6),
                          Text('فصيلة $bloodType',
                              style: AppTextStyles.labelMedium
                                  .copyWith(color: AppColors.danger)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isEditing) ...[
            const SizedBox(height: 16),
            const Divider(color: AppColors.divider),
            const SizedBox(height: 12),
            Text('اختر فصيلة الدم',
                style: AppTextStyles.labelMedium,
                textDirection: TextDirection.rtl),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _types.map((t) {
                final sel = t == bloodType;
                return GestureDetector(
                  onTap: () => onChanged(t),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel
                          ? AppColors.danger.withOpacity(0.2)
                          : AppColors.bgCardAlt,
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusFull),
                      border: Border.all(
                        color: sel
                            ? AppColors.danger
                            : AppColors.border,
                        width: sel ? 1.5 : 1,
                      ),
                    ),
                    child: Text(t,
                        style: AppTextStyles.titleMedium.copyWith(
                          color: sel ? AppColors.danger : AppColors.textMuted,
                        )),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Medical Section ──────────────────────────────────────────────────────────
class _MedicalSection extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final List<String> items;
  final bool isEditing;
  final String emptyText;
  final VoidCallback onAdd;
  final ValueChanged<int> onDelete;

  const _MedicalSection({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.items,
    required this.isEditing,
    required this.emptyText,
    required this.onAdd,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (isEditing)
                GestureDetector(
                  onTap: onAdd,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGlow,
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusFull),
                      border:
                          Border.all(color: AppColors.primary.withOpacity(0.4)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.add_rounded,
                            color: AppColors.primary, size: 16),
                        const SizedBox(width: 4),
                        Text('إضافة',
                            style: AppTextStyles.labelMedium
                                .copyWith(color: AppColors.primary)),
                      ],
                    ),
                  ),
                )
              else
                const SizedBox(),
              Row(
                children: [
                  Text(title, style: AppTextStyles.titleLarge),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.12),
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusM),
                    ),
                    child: Icon(icon, color: iconColor, size: 20),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(emptyText,
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textDisabled)),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: List.generate(items.length, (i) {
                return _ItemChip(
                  label: items[i],
                  color: iconColor,
                  isEditing: isEditing,
                  onDelete: () => onDelete(i),
                );
              }),
            ),
        ],
      ),
    );
  }
}

class _ItemChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool isEditing;
  final VoidCallback onDelete;

  const _ItemChip({
    required this.label,
    required this.color,
    required this.isEditing,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(isEditing ? 6 : 12, 6, 12, 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isEditing) ...[
            GestureDetector(
              onTap: onDelete,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: AppColors.danger.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close_rounded,
                    color: AppColors.danger, size: 12),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(label,
              style:
                  AppTextStyles.labelMedium.copyWith(color: color)),
        ],
      ),
    );
  }
}

// ─── Doctor Card ──────────────────────────────────────────────────────────────
class _DoctorCard extends StatelessWidget {
  final String doctorName, doctorPhone, insurance;
  final bool isEditing;

  const _DoctorCard({
    required this.doctorName,
    required this.doctorPhone,
    required this.insurance,
    required this.isEditing,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('الطبيب والتأمين', style: AppTextStyles.titleLarge),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
                child: const Icon(Icons.medical_services_rounded,
                    color: AppColors.success, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _InfoRow(icon: Icons.person_rounded,
              label: 'الطبيب', value: doctorName, color: AppColors.primary),
          const SizedBox(height: 10),
          _InfoRow(icon: Icons.phone_rounded,
              label: 'هاتف', value: doctorPhone, color: AppColors.success),
          const SizedBox(height: 10),
          _InfoRow(icon: Icons.security_rounded,
              label: 'تأمين', value: insurance, color: AppColors.info),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;

  const _InfoRow({
    required this.icon, required this.label,
    required this.value, required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: Text(value,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textPrimary),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl),
        ),
        const SizedBox(width: 8),
        Text(label, style: AppTextStyles.labelSmall),
        const SizedBox(width: 8),
        Icon(icon, color: color, size: 16),
      ],
    );
  }
}

// ─── Emergency Notes ──────────────────────────────────────────────────────────
class _EmergencyNotesCard extends StatelessWidget {
  final String notes;
  final bool isEditing;
  final ValueChanged<String> onChanged;

  const _EmergencyNotesCard({
    required this.notes,
    required this.isEditing,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderColor: AppColors.warning.withOpacity(0.4),
      backgroundColor: AppColors.warning.withOpacity(0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('ملاحظات الطوارئ', style: AppTextStyles.titleLarge),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
                child: const Icon(Icons.priority_high_rounded,
                    color: AppColors.warning, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          isEditing
              ? TextFormField(
                  initialValue: notes,
                  maxLines: 3,
                  textDirection: TextDirection.rtl,
                  style: AppTextStyles.bodyMedium,
                  onChanged: onChanged,
                  decoration: InputDecoration(
                    hintText: 'أضف ملاحظات مهمة لفرق الإسعاف...',
                    hintStyle: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textMuted),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusL),
                      borderSide:
                          const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusL),
                      borderSide: const BorderSide(
                          color: AppColors.warning, width: 2),
                    ),
                    filled: true,
                    fillColor: AppColors.bgCardAlt,
                  ),
                )
              : Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.bgCardAlt,
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusL),
                  ),
                  child: Text(
                    notes.isEmpty ? 'لا توجد ملاحظات' : notes,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: notes.isEmpty
                          ? AppColors.textDisabled
                          : AppColors.textPrimary,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ),
        ],
      ),
    );
  }
}

// ─── Info Chip ────────────────────────────────────────────────────────────────
class _InfoChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _InfoChip(
      {required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Text(label,
              style: AppTextStyles.labelSmall.copyWith(color: color)),
        ],
      ),
    );
  }
}
