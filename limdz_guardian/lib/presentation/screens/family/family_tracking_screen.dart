import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../widgets/common/glass_card.dart';

class FamilyTrackingScreen extends StatefulWidget {
  const FamilyTrackingScreen({super.key});

  @override
  State<FamilyTrackingScreen> createState() => _FamilyTrackingScreenState();
}

class _FamilyTrackingScreenState extends State<FamilyTrackingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isSharingLocation = false;

  // Mock family members
  final List<_FamilyMember> _members = [
    _FamilyMember(
      name: 'الأم',
      phone: '0551234567',
      status: 'آمنة',
      location: 'حي السلام، الجزائر',
      lastSeen: 'منذ 3 دقائق',
      battery: 78,
      color: const Color(0xFFE91E8C),
      isOnline: true,
    ),
    _FamilyMember(
      name: 'الأب',
      phone: '0559876543',
      status: 'في العمل',
      location: 'وسط المدينة',
      lastSeen: 'منذ 8 دقائق',
      battery: 45,
      color: AppColors.primary,
      isOnline: true,
    ),
    _FamilyMember(
      name: 'سارة',
      phone: '0555555555',
      status: 'في الجامعة',
      location: 'جامعة الجزائر 1',
      lastSeen: 'منذ 15 دقيقة',
      battery: 92,
      color: const Color(0xFF29B6F6),
      isOnline: true,
    ),
    _FamilyMember(
      name: 'أحمد',
      phone: '0550000000',
      status: 'في المنزل',
      location: 'المنزل',
      lastSeen: 'منذ 1 دقيقة',
      battery: 20,
      color: AppColors.warning,
      isOnline: true,
    ),
  ];

  final List<_SafeZone> _zones = [
    _SafeZone(name: 'المنزل', type: 'safe', address: 'حي السلام، الجزائر', radius: 200),
    _SafeZone(name: 'الجامعة', type: 'safe', address: 'جامعة الجزائر 1', radius: 500),
    _SafeZone(name: 'منطقة خطرة', type: 'danger', address: 'المنطقة الصناعية', radius: 300),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
                  _buildMembersTab(),
                  _buildMapTab(),
                  _buildZonesTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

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
          Text('تتبع العائلة', style: AppTextStyles.headlineMedium),
          const Spacer(),
          // Location sharing toggle
          GestureDetector(
            onTap: () => setState(() => _isSharingLocation = !_isSharingLocation),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _isSharingLocation
                    ? AppColors.primaryGlow
                    : AppColors.bgCard,
                borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                border: Border.all(
                  color: _isSharingLocation
                      ? AppColors.primary
                      : AppColors.border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _isSharingLocation
                        ? Icons.location_on_rounded
                        : Icons.location_off_rounded,
                    color: _isSharingLocation
                        ? AppColors.primary
                        : AppColors.textMuted,
                    size: 16,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    _isSharingLocation ? 'مشارك' : 'متوقف',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: _isSharingLocation
                          ? AppColors.primary
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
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
          Tab(text: 'الأعضاء'),
          Tab(text: 'الخريطة'),
          Tab(text: 'المناطق'),
        ],
      ),
    );
  }

  // ─── Members Tab ───────────────────────────────────────────────────────────
  Widget _buildMembersTab() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      physics: const BouncingScrollPhysics(),
      itemCount: _members.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        if (i == _members.length) {
          return _buildAddMemberButton();
        }
        return _MemberCard(member: _members[i])
            .animate(delay: Duration(milliseconds: i * 80))
            .fadeIn(duration: 400.ms)
            .slideY(begin: 0.05, end: 0);
      },
    );
  }

  Widget _buildAddMemberButton() {
    return GestureDetector(
      onTap: () => _showAddMemberSheet(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 80),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppConstants.radiusXL),
          border: Border.all(
              color: AppColors.primary.withOpacity(0.3),
              style: BorderStyle.solid),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: AppColors.primaryGlow,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add_rounded,
                  color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 10),
            Text('إضافة عضو للعائلة',
                style: AppTextStyles.titleMedium
                    .copyWith(color: AppColors.primary)),
          ],
        ),
      ),
    ).animate(delay: 400.ms).fadeIn();
  }

  // ─── Map Tab ───────────────────────────────────────────────────────────────
  Widget _buildMapTab() {
    return Column(
      children: [
        // Map placeholder (replace with GoogleMap widget)
        Expanded(
          flex: 3,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(AppConstants.radiusXL),
              border: Border.all(color: AppColors.border),
            ),
            child: Stack(
              children: [
                // Map background
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppConstants.radiusXL),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          AppColors.primary.withOpacity(0.05),
                          AppColors.bgCard,
                        ],
                      ),
                    ),
                    child: CustomPaint(
                      painter: _MapGridPainter(),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),

                // Member dots
                ..._buildMemberDots(),

                // Center label
                const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.map_rounded,
                          color: AppColors.textMuted, size: 48),
                      SizedBox(height: 8),
                    ],
                  ),
                ),

                // Map controls
                Positioned(
                  top: 12, left: 12,
                  child: Column(
                    children: [
                      _MapControl(icon: Icons.add_rounded),
                      const SizedBox(height: 8),
                      _MapControl(icon: Icons.remove_rounded),
                      const SizedBox(height: 8),
                      _MapControl(icon: Icons.my_location_rounded,
                          color: AppColors.primary),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 400.ms),

        const SizedBox(height: 12),

        // Members bottom strip
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _members.length,
            itemBuilder: (_, i) {
              final m = _members[i];
              return GestureDetector(
                onTap: () {},
                child: Container(
                  width: 70,
                  margin: const EdgeInsets.only(left: 10),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(AppConstants.radiusL),
                    border: Border.all(color: m.color.withOpacity(0.4)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: m.color.withOpacity(0.2),
                        child: Text(m.name[0],
                            style: AppTextStyles.titleMedium
                                .copyWith(color: m.color)),
                      ),
                      const SizedBox(height: 5),
                      Text(m.name,
                          style: AppTextStyles.labelSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      Container(
                        width: 6, height: 6,
                        decoration: BoxDecoration(
                          color: m.isOnline
                              ? AppColors.success
                              : AppColors.textMuted,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 16),
      ],
    );
  }

  List<Widget> _buildMemberDots() {
    final positions = [
      const Offset(0.3, 0.4),
      const Offset(0.6, 0.3),
      const Offset(0.5, 0.6),
      const Offset(0.7, 0.55),
    ];
    return List.generate(_members.length, (i) {
      final m = _members[i];
      return Positioned(
        left: MediaQuery.of(context).size.width * positions[i].dx - 60,
        top: (MediaQuery.of(context).size.height * 0.35) * positions[i].dy,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: m.color,
                borderRadius: BorderRadius.circular(AppConstants.radiusFull),
              ),
              child: Text(m.name,
                  style: AppTextStyles.labelSmall
                      .copyWith(color: Colors.white, fontSize: 9)),
            ),
            Container(
              width: 10, height: 10,
              decoration: BoxDecoration(
                color: m.color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: m.color.withOpacity(0.5), blurRadius: 8)
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  // ─── Zones Tab ─────────────────────────────────────────────────────────────
  Widget _buildZonesTab() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      physics: const BouncingScrollPhysics(),
      children: [
        // Info banner
        GlassCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded,
                  color: AppColors.primary, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'ستصلك إشعارات عند دخول أو خروج أفراد العائلة من هذه المناطق',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.primary),
                  textDirection: TextDirection.rtl,
                ),
              ),
            ],
          ),
        ).animate().fadeIn(),

        const SizedBox(height: 16),

        Text('المناطق المحددة',
            style: AppTextStyles.titleLarge,
            textDirection: TextDirection.rtl)
            .animate(delay: 100.ms).fadeIn(),

        const SizedBox(height: 12),

        ..._zones.asMap().entries.map((e) {
          return _ZoneCard(zone: e.value)
              .animate(delay: Duration(milliseconds: 150 + e.key * 80))
              .fadeIn(duration: 400.ms)
              .slideY(begin: 0.05, end: 0);
        }),

        const SizedBox(height: 16),

        // Add zone button
        GestureDetector(
          onTap: () {},
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(AppConstants.radiusXL),
              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.primaryGlow,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add_location_rounded,
                      color: AppColors.primary, size: 18),
                ),
                const SizedBox(width: 10),
                Text('إضافة منطقة جديدة',
                    style: AppTextStyles.titleMedium
                        .copyWith(color: AppColors.primary)),
              ],
            ),
          ),
        ).animate(delay: 400.ms).fadeIn(),

        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildFAB() {
    return GestureDetector(
      onTap: () => _showShareLocationSheet(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
          boxShadow: [
            BoxShadow(color: AppColors.shadowGreen, blurRadius: 20)
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.share_location_rounded,
                color: Colors.black, size: 20),
            const SizedBox(width: 8),
            Text('مشاركة موقعي',
                style: AppTextStyles.titleMedium
                    .copyWith(color: Colors.black)),
          ],
        ),
      ),
    );
  }

  void _showAddMemberSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _AddMemberSheet(),
    );
  }

  void _showShareLocationSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _ShareLocationSheet(
        members: _members,
        onShare: () {
          setState(() => _isSharingLocation = true);
          Navigator.pop(context);
        },
      ),
    );
  }
}

// ─── Member Card ──────────────────────────────────────────────────────────────
class _MemberCard extends StatelessWidget {
  final _FamilyMember member;
  const _MemberCard({required this.member});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderColor: member.color.withOpacity(0.3),
      child: Row(
        children: [
          // Actions
          Column(
            children: [
              _ActionBtn(
                icon: Icons.phone_rounded,
                color: AppColors.success,
                onTap: () {},
              ),
              const SizedBox(height: 8),
              _ActionBtn(
                icon: Icons.message_rounded,
                color: AppColors.primary,
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Battery
                    Row(
                      children: [
                        Text('${member.battery}%',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: member.battery < 25
                                  ? AppColors.danger
                                  : AppColors.textMuted,
                            )),
                        const SizedBox(width: 3),
                        Icon(
                          member.battery > 70
                              ? Icons.battery_full_rounded
                              : member.battery > 25
                                  ? Icons.battery_4_bar_rounded
                                  : Icons.battery_alert_rounded,
                          color: member.battery < 25
                              ? AppColors.danger
                              : AppColors.textMuted,
                          size: 14,
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Text(member.lastSeen, style: AppTextStyles.labelSmall),
                    const SizedBox(width: 8),
                    // Online dot
                    Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        color: member.isOnline
                            ? AppColors.success
                            : AppColors.textMuted,
                        shape: BoxShape.circle,
                        boxShadow: member.isOnline
                            ? [
                                BoxShadow(
                                    color: AppColors.success.withOpacity(0.4),
                                    blurRadius: 6)
                              ]
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(member.name,
                    style: AppTextStyles.headlineSmall,
                    textDirection: TextDirection.rtl),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(member.status,
                        style: AppTextStyles.labelMedium
                            .copyWith(color: member.color)),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: member.color.withOpacity(0.12),
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusFull),
                      ),
                      child: Icon(Icons.circle, color: member.color, size: 6),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(member.location,
                        style: AppTextStyles.bodySmall,
                        textDirection: TextDirection.rtl),
                    const SizedBox(width: 4),
                    const Icon(Icons.location_on_rounded,
                        color: AppColors.textMuted, size: 13),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Avatar
          Stack(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: member.color.withOpacity(0.2),
                child: Text(member.name[0],
                    style: AppTextStyles.headlineMedium
                        .copyWith(color: member.color)),
              ),
              Positioned(
                right: 0, bottom: 0,
                child: Container(
                  width: 12, height: 12,
                  decoration: BoxDecoration(
                    color: member.isOnline
                        ? AppColors.success
                        : AppColors.textMuted,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.bgCard, width: 2),
                  ),
                ),
              ),
            ],
          ),
        ],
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
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}

// ─── Zone Card ────────────────────────────────────────────────────────────────
class _ZoneCard extends StatelessWidget {
  final _SafeZone zone;
  const _ZoneCard({required this.zone});

  @override
  Widget build(BuildContext context) {
    final isSafe = zone.type == 'safe';
    final color = isSafe ? AppColors.primary : AppColors.danger;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(AppConstants.radiusXL),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          // Delete
          GestureDetector(
            onTap: () {},
            child: Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: AppColors.danger.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.danger, size: 18),
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(zone.name,
                        style: AppTextStyles.titleLarge,
                        textDirection: TextDirection.rtl),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusFull),
                      ),
                      child: Text(
                        isSafe ? 'آمنة' : 'خطرة',
                        style: AppTextStyles.labelSmall
                            .copyWith(color: color),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(zone.address,
                    style: AppTextStyles.bodySmall,
                    textDirection: TextDirection.rtl),
                const SizedBox(height: 4),
                Text('نطاق: ${zone.radius} متر',
                    style: AppTextStyles.labelSmall),
              ],
            ),
          ),
          const SizedBox(width: 12),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppConstants.radiusL),
            ),
            child: Icon(
              isSafe ? Icons.verified_rounded : Icons.dangerous_rounded,
              color: color,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Add Member Sheet ─────────────────────────────────────────────────────────
class _AddMemberSheet extends StatelessWidget {
  final _ctrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('إضافة عضو للعائلة',
              style: AppTextStyles.headlineSmall,
              textDirection: TextDirection.rtl),
          const SizedBox(height: 6),
          Text('سيتلقى العضو دعوة للانضمام لدائرتك',
              style: AppTextStyles.bodySmall,
              textDirection: TextDirection.rtl),
          const SizedBox(height: 20),
          TextField(
            controller: _ctrl,
            textDirection: TextDirection.ltr,
            keyboardType: TextInputType.phone,
            style: AppTextStyles.bodyLarge,
            decoration: InputDecoration(
              hintText: '05XXXXXXXX',
              prefixText: '+213 ',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusL),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusL),
                borderSide: const BorderSide(color: AppColors.primary, width: 2),
              ),
              filled: true,
              fillColor: AppColors.bgCardAlt,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إرسال دعوة'),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Share Location Sheet ─────────────────────────────────────────────────────
class _ShareLocationSheet extends StatelessWidget {
  final List<_FamilyMember> members;
  final VoidCallback onShare;
  const _ShareLocationSheet({required this.members, required this.onShare});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('مشاركة الموقع مع',
              style: AppTextStyles.headlineSmall,
              textDirection: TextDirection.rtl),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.end,
            children: members.map((m) => _MemberChip(member: m)).toList(),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: onShare,
              child: const Text('مشاركة الآن'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberChip extends StatefulWidget {
  final _FamilyMember member;
  const _MemberChip({required this.member});

  @override
  State<_MemberChip> createState() => _MemberChipState();
}

class _MemberChipState extends State<_MemberChip> {
  bool _selected = true;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _selected = !_selected),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: _selected
              ? widget.member.color.withOpacity(0.15)
              : AppColors.bgCardAlt,
          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
          border: Border.all(
            color: _selected
                ? widget.member.color
                : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_selected) ...[
              Icon(Icons.check_rounded,
                  color: widget.member.color, size: 14),
              const SizedBox(width: 5),
            ],
            Text(widget.member.name,
                style: AppTextStyles.labelMedium.copyWith(
                  color: _selected
                      ? widget.member.color
                      : AppColors.textMuted,
                )),
          ],
        ),
      ),
    );
  }
}

// ─── Map Control ─────────────────────────────────────────────────────────────
class _MapControl extends StatelessWidget {
  final IconData icon;
  final Color? color;
  const _MapControl({required this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36, height: 36,
      decoration: BoxDecoration(
        color: AppColors.bgCard.withOpacity(0.9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Icon(icon,
          color: color ?? AppColors.textSecondary, size: 18),
    );
  }
}

// ─── Grid Painter ─────────────────────────────────────────────────────────────
class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.border.withOpacity(0.4)
      ..strokeWidth = 0.5;

    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── Data Models ──────────────────────────────────────────────────────────────
class _FamilyMember {
  final String name, phone, status, location, lastSeen;
  final int battery;
  final Color color;
  final bool isOnline;

  const _FamilyMember({
    required this.name,
    required this.phone,
    required this.status,
    required this.location,
    required this.lastSeen,
    required this.battery,
    required this.color,
    required this.isOnline,
  });
}

class _SafeZone {
  final String name, type, address;
  final double radius;
  const _SafeZone({
    required this.name,
    required this.type,
    required this.address,
    required this.radius,
  });
}
