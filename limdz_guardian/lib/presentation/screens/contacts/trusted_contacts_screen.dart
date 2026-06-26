import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../widgets/common/glass_card.dart';

class TrustedContactsScreen extends StatefulWidget {
  const TrustedContactsScreen({super.key});

  @override
  State<TrustedContactsScreen> createState() => _TrustedContactsScreenState();
}

class _TrustedContactsScreenState extends State<TrustedContactsScreen> {
  final List<_Contact> _contacts = [
    _Contact(id: '1', name: 'الأم', phone: '0551234567',
        relationship: 'mother', priority: 1, notifyOnSos: true),
    _Contact(id: '2', name: 'الأب', phone: '0559876543',
        relationship: 'father', priority: 2, notifyOnSos: true),
    _Contact(id: '3', name: 'سارة', phone: '0555555555',
        relationship: 'sister', priority: 3, notifyOnSos: false),
  ];

  static const _maxContacts = AppConstants.maxContacts;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildCountBanner(),
            Expanded(
              child: _contacts.isEmpty
                  ? _buildEmpty()
                  : _buildList(),
            ),
          ],
        ),
      ),
      floatingActionButton: _contacts.length < _maxContacts
          ? _buildFAB()
          : null,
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
          Text('جهات الاتصال الموثوقة',
              style: AppTextStyles.headlineMedium),
          const Spacer(),
          const SizedBox(width: 42),
        ],
      ),
    );
  }

  Widget _buildCountBanner() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.12),
            AppColors.primary.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Text(
            'سيتلقى هؤلاء إشعار طوارئ فوري عند الضغط على SOS',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary),
            textDirection: TextDirection.rtl,
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(AppConstants.radiusFull),
            ),
            child: Text(
              '${_contacts.length}/$_maxContacts',
              style: AppTextStyles.labelMedium
                  .copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildList() {
    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: _contacts.length,
      onReorder: (oldIndex, newIndex) {
        setState(() {
          if (newIndex > oldIndex) newIndex--;
          final item = _contacts.removeAt(oldIndex);
          _contacts.insert(newIndex, item);
          // Update priorities
          for (int i = 0; i < _contacts.length; i++) {
            _contacts[i] = _Contact(
              id: _contacts[i].id,
              name: _contacts[i].name,
              phone: _contacts[i].phone,
              relationship: _contacts[i].relationship,
              priority: i + 1,
              notifyOnSos: _contacts[i].notifyOnSos,
            );
          }
        });
      },
      itemBuilder: (_, i) {
        return _ContactCard(
          key: ValueKey(_contacts[i].id),
          contact: _contacts[i],
          index: i,
          onEdit: () => _showContactSheet(contact: _contacts[i], index: i),
          onDelete: () => _deleteContact(i),
          onToggleSos: (v) => setState(() {
            _contacts[i] = _Contact(
              id: _contacts[i].id,
              name: _contacts[i].name,
              phone: _contacts[i].phone,
              relationship: _contacts[i].relationship,
              priority: _contacts[i].priority,
              notifyOnSos: v,
            );
          }),
        )
            .animate(delay: Duration(milliseconds: i * 70))
            .fadeIn(duration: 350.ms)
            .slideY(begin: 0.05, end: 0);
      },
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.primaryGlow,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.people_outline_rounded,
                color: AppColors.primary, size: 52),
          ).animate().scale(curve: Curves.elasticOut),
          const SizedBox(height: 20),
          Text('لا توجد جهات اتصال',
              style: AppTextStyles.headlineSmall,
              textDirection: TextDirection.rtl)
              .animate(delay: 200.ms).fadeIn(),
          const SizedBox(height: 8),
          Text(
            'أضف أشخاصاً موثوقين سيتلقون\nإشعار الطوارئ الفوري',
            style: AppTextStyles.bodyMedium,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
          ).animate(delay: 300.ms).fadeIn(),
        ],
      ),
    );
  }

  Widget _buildFAB() {
    return GestureDetector(
      onTap: () => _showContactSheet(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
          boxShadow: [BoxShadow(color: AppColors.shadowGreen, blurRadius: 20)],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person_add_rounded, color: Colors.black, size: 20),
            const SizedBox(width: 8),
            Text('إضافة جهة اتصال',
                style: AppTextStyles.titleMedium.copyWith(color: Colors.black)),
          ],
        ),
      ),
    );
  }

  void _deleteContact(int index) {
    final contact = _contacts[index];
    setState(() => _contacts.removeAt(index));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم حذف ${contact.name}',
            textDirection: TextDirection.rtl,
            style: AppTextStyles.bodyMedium),
        action: SnackBarAction(
          label: 'تراجع',
          textColor: AppColors.primary,
          onPressed: () => setState(() => _contacts.insert(index, contact)),
        ),
        backgroundColor: AppColors.bgCard,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showContactSheet({_Contact? contact, int? index}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _ContactFormSheet(
        contact: contact,
        onSave: (c) {
          setState(() {
            if (index != null) {
              _contacts[index] = c;
            } else {
              _contacts.add(c);
            }
          });
        },
      ),
    );
  }
}

// ─── Contact Card ─────────────────────────────────────────────────────────────
class _ContactCard extends StatelessWidget {
  final _Contact contact;
  final int index;
  final VoidCallback onEdit, onDelete;
  final ValueChanged<bool> onToggleSos;

  const _ContactCard({
    super.key,
    required this.contact,
    required this.index,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleSos,
  });

  static const _relConfig = {
    'father':  (labelAr: 'الأب',     icon: Icons.man_rounded,      color: AppColors.primary),
    'mother':  (labelAr: 'الأم',     icon: Icons.woman_rounded,     color: Color(0xFFE91E8C)),
    'brother': (labelAr: 'الأخ',     icon: Icons.man_2_rounded,     color: Color(0xFF29B6F6)),
    'sister':  (labelAr: 'الأخت',   icon: Icons.woman_2_rounded,   color: Color(0xFFAB47BC)),
    'husband': (labelAr: 'الزوج',   icon: Icons.man_rounded,       color: AppColors.info),
    'wife':    (labelAr: 'الزوجة',  icon: Icons.woman_rounded,     color: Color(0xFFE91E8C)),
    'friend':  (labelAr: 'صديق',    icon: Icons.people_rounded,    color: AppColors.warning),
    'doctor':  (labelAr: 'الطبيب',  icon: Icons.medical_services_rounded, color: AppColors.success),
    'other':   (labelAr: 'آخر',     icon: Icons.person_rounded,    color: AppColors.textMuted),
  };

  @override
  Widget build(BuildContext context) {
    final rel = _relConfig[contact.relationship] ??
        (labelAr: 'آخر', icon: Icons.person_rounded, color: AppColors.textMuted);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        borderColor: contact.notifyOnSos
            ? AppColors.primary.withOpacity(0.3)
            : AppColors.border,
        child: Column(
          children: [
            Row(
              children: [
                // Drag handle
                const Icon(Icons.drag_handle_rounded,
                    color: AppColors.textMuted, size: 20),
                const SizedBox(width: 10),

                // Avatar
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: rel.color.withOpacity(0.15),
                      child: Text(contact.name[0],
                          style: AppTextStyles.headlineMedium
                              .copyWith(color: rel.color)),
                    ),
                    Positioned(
                      right: 0, bottom: 0,
                      child: Container(
                        width: 16, height: 16,
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: AppColors.bgCard, width: 1.5),
                        ),
                        child: Center(
                          child: Text('${contact.priority}',
                              style: AppTextStyles.labelSmall.copyWith(
                                  fontSize: 8, color: rel.color)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(contact.name,
                          style: AppTextStyles.titleLarge,
                          textDirection: TextDirection.rtl),
                      const SizedBox(height: 3),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(contact.phone,
                              style: AppTextStyles.bodySmall.copyWith(
                                  fontFamily: 'Inter'),
                              textDirection: TextDirection.ltr),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: rel.color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(
                                  AppConstants.radiusFull),
                            ),
                            child: Text(rel.labelAr,
                                style: AppTextStyles.labelSmall
                                    .copyWith(color: rel.color)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            const Divider(color: AppColors.divider, height: 1),
            const SizedBox(height: 12),

            Row(
              children: [
                // Delete
                _ActionBtn(
                  icon: Icons.delete_outline_rounded,
                  color: AppColors.danger,
                  onTap: onDelete,
                ),
                const SizedBox(width: 8),
                // Edit
                _ActionBtn(
                  icon: Icons.edit_rounded,
                  color: AppColors.textMuted,
                  onTap: onEdit,
                ),
                const SizedBox(width: 8),
                // Call
                _ActionBtn(
                  icon: Icons.call_rounded,
                  color: AppColors.success,
                  onTap: () {},
                ),
                const Spacer(),
                // SOS toggle
                Row(
                  children: [
                    Text('إشعار SOS',
                        style: AppTextStyles.labelSmall),
                    const SizedBox(width: 8),
                    Transform.scale(
                      scale: 0.85,
                      child: Switch(
                        value: contact.notifyOnSos,
                        onChanged: onToggleSos,
                        activeColor: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Icon(icon, color: color, size: 17),
      ),
    );
  }
}

// ─── Contact Form Sheet ───────────────────────────────────────────────────────
class _ContactFormSheet extends StatefulWidget {
  final _Contact? contact;
  final ValueChanged<_Contact> onSave;
  const _ContactFormSheet({this.contact, required this.onSave});

  @override
  State<_ContactFormSheet> createState() => _ContactFormSheetState();
}

class _ContactFormSheetState extends State<_ContactFormSheet> {
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  String _relationship = 'other';

  static const _relationships = [
    (value: 'father',  labelAr: 'الأب',    icon: Icons.man_rounded),
    (value: 'mother',  labelAr: 'الأم',    icon: Icons.woman_rounded),
    (value: 'brother', labelAr: 'الأخ',    icon: Icons.man_2_rounded),
    (value: 'sister',  labelAr: 'الأخت',  icon: Icons.woman_2_rounded),
    (value: 'husband', labelAr: 'الزوج',  icon: Icons.man_rounded),
    (value: 'wife',    labelAr: 'الزوجة', icon: Icons.woman_rounded),
    (value: 'friend',  labelAr: 'صديق',   icon: Icons.people_rounded),
    (value: 'doctor',  labelAr: 'طبيب',   icon: Icons.medical_services_rounded),
    (value: 'other',   labelAr: 'آخر',    icon: Icons.person_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.contact?.name ?? '');
    _phoneCtrl = TextEditingController(text: widget.contact?.phone ?? '');
    _relationship = widget.contact?.relationship ?? 'other';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty) return;
    widget.onSave(_Contact(
      id: widget.contact?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      relationship: _relationship,
      priority: widget.contact?.priority ?? 1,
      notifyOnSos: widget.contact?.notifyOnSos ?? true,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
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

            Text(
              widget.contact == null ? 'إضافة جهة اتصال' : 'تعديل جهة الاتصال',
              style: AppTextStyles.headlineSmall,
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 20),

            // Name
            _SheetField(
              controller: _nameCtrl,
              label: 'الاسم',
              hint: 'أدخل الاسم الكامل',
              icon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 14),

            // Phone
            _SheetField(
              controller: _phoneCtrl,
              label: 'رقم الهاتف',
              hint: '05XXXXXXXX',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              isLtr: true,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
            ),
            const SizedBox(height: 16),

            // Relationship
            Text('العلاقة', style: AppTextStyles.labelMedium
                .copyWith(color: AppColors.textSecondary),
                textDirection: TextDirection.rtl),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: _relationships.map((r) {
                final sel = _relationship == r.value;
                return GestureDetector(
                  onTap: () => setState(() => _relationship = r.value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: sel
                          ? AppColors.primaryGlow
                          : AppColors.bgCardAlt,
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusFull),
                      border: Border.all(
                        color: sel ? AppColors.primary : AppColors.border,
                        width: sel ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(r.labelAr,
                            style: AppTextStyles.labelMedium.copyWith(
                              color: sel
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                            )),
                        const SizedBox(width: 5),
                        Icon(r.icon,
                            size: 14,
                            color: sel
                                ? AppColors.primary
                                : AppColors.textMuted),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(widget.contact == null ? 'إضافة' : 'حفظ'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  final TextEditingController controller;
  final String label, hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool isLtr;

  const _SheetField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.inputFormatters,
    this.isLtr = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(label,
            style: AppTextStyles.labelMedium
                .copyWith(color: AppColors.textSecondary),
            textDirection: TextDirection.rtl),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
          style: AppTextStyles.bodyLarge,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.bodyLarge
                .copyWith(color: AppColors.textDisabled),
            prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusL),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusL),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusL),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 2),
            ),
            filled: true,
            fillColor: AppColors.bgCardAlt,
          ),
        ),
      ],
    );
  }
}

// ─── Data Model ───────────────────────────────────────────────────────────────
class _Contact {
  final String id, name, phone, relationship;
  final int priority;
  final bool notifyOnSos;

  const _Contact({
    required this.id,
    required this.name,
    required this.phone,
    required this.relationship,
    required this.priority,
    required this.notifyOnSos,
  });
}
