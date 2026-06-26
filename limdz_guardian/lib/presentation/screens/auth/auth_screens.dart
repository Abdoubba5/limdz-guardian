import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../widgets/common/glass_card.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  final VoidCallback onGoRegister;
  const LoginScreen({
    super.key,
    required this.onLoginSuccess,
    required this.onGoRegister,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  String get _phone => _phoneController.text.trim();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    // TODO: Supabase signInWithOtp(phone: _phone)
    await Future.delayed(const Duration(milliseconds: 1200));
    setState(() => _isLoading = false);
    if (mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => OtpVerifyScreen(
            phone: _phone,
            onVerified: widget.onLoginSuccess,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 48),

                // ─── Logo ───────────────────────────────────────────────────
                _AuthLogo().animate().fadeIn(duration: 600.ms).scale(
                      begin: const Offset(0.8, 0.8),
                      curve: Curves.elasticOut,
                    ),

                const SizedBox(height: 40),

                // ─── Title ──────────────────────────────────────────────────
                Text(
                  'مرحباً بك',
                  style: AppTextStyles.displaySmall,
                  textDirection: TextDirection.rtl,
                ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.1, end: 0),

                const SizedBox(height: 8),

                Text(
                  'أدخل رقم هاتفك للمتابعة',
                  style: AppTextStyles.bodyMedium,
                  textDirection: TextDirection.rtl,
                ).animate(delay: 300.ms).fadeIn(),

                const SizedBox(height: 40),

                // ─── Phone Field ─────────────────────────────────────────────
                GlassCard(
                  padding: const EdgeInsets.all(AppConstants.spacingL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'رقم الهاتف',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textDirection: TextDirection.ltr,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        style: AppTextStyles.bodyLarge,
                        decoration: InputDecoration(
                          hintText: '05XXXXXXXX',
                          hintStyle: AppTextStyles.bodyLarge.copyWith(
                            color: AppColors.textDisabled,
                          ),
                          prefixIcon: Container(
                            margin: const EdgeInsets.all(8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.bgCardAlt,
                              borderRadius:
                                  BorderRadius.circular(AppConstants.radiusS),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              '🇩🇿 +213',
                              style: AppTextStyles.labelMedium,
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppConstants.radiusL),
                            borderSide:
                                const BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppConstants.radiusL),
                            borderSide:
                                const BorderSide(color: AppColors.border),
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
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'أدخل رقم الهاتف';
                          if (v.length < 9) return 'رقم غير صحيح';
                          return null;
                        },
                      ),
                    ],
                  ),
                ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.08, end: 0),

                const SizedBox(height: 24),

                // ─── Submit ──────────────────────────────────────────────────
                _PrimaryButton(
                  label: 'إرسال رمز التحقق',
                  isLoading: _isLoading,
                  onTap: _submit,
                ).animate(delay: 500.ms).fadeIn(),

                const SizedBox(height: 20),

                // ─── Register Link ───────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: widget.onGoRegister,
                      child: Text(
                        'إنشاء حساب جديد',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    Text(
                      'ليس لديك حساب؟',
                      style: AppTextStyles.bodySmall,
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ).animate(delay: 600.ms).fadeIn(),

                const SizedBox(height: 32),

                // ─── Emergency hint ──────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.dangerGlow.withOpacity(0.08),
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusL),
                    border: Border.all(
                        color: AppColors.danger.withOpacity(0.2)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          color: AppColors.danger, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'في حالات الطوارئ اتصل بـ 17 أو 15',
                        style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.danger),
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ),
                ).animate(delay: 700.ms).fadeIn(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Register Screen ─────────────────────────────────────────────────────────
class RegisterScreen extends StatefulWidget {
  final VoidCallback onRegisterSuccess;
  final VoidCallback onGoLogin;
  const RegisterScreen({
    super.key,
    required this.onRegisterSuccess,
    required this.onGoLogin,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String _selectedMode = AppConstants.modeDefault;

  static const _modes = [
    (value: 'default', labelAr: 'عادي', icon: Icons.person_rounded),
    (value: 'women', labelAr: 'وضع المرأة', icon: Icons.woman_rounded),
    (value: 'student', labelAr: 'طالب', icon: Icons.school_rounded),
    (value: 'elderly', labelAr: 'كبار السن', icon: Icons.elderly_rounded),
    (value: 'traveler', labelAr: 'مسافر', icon: Icons.flight_rounded),
  ];

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    setState(() => _isLoading = false);
    if (mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => OtpVerifyScreen(
            phone: _phoneController.text.trim(),
            onVerified: widget.onRegisterSuccess,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 32),

                _AuthLogo(small: true)
                    .animate()
                    .fadeIn(duration: 500.ms),

                const SizedBox(height: 28),

                Text(
                  'إنشاء حساب جديد',
                  style: AppTextStyles.displaySmall,
                  textDirection: TextDirection.rtl,
                ).animate(delay: 150.ms).fadeIn(),

                const SizedBox(height: 6),
                Text(
                  'انضم إلى منظومة الأمان الجزائرية',
                  style: AppTextStyles.bodyMedium,
                  textDirection: TextDirection.rtl,
                ).animate(delay: 200.ms).fadeIn(),

                const SizedBox(height: 28),

                // ─── Fields ──────────────────────────────────────────────────
                GlassCard(
                  padding: const EdgeInsets.all(AppConstants.spacingL),
                  child: Column(
                    children: [
                      _FormField(
                        controller: _nameController,
                        label: 'الاسم الكامل',
                        hint: 'أدخل اسمك الكامل',
                        icon: Icons.person_outline_rounded,
                        validator: (v) => (v == null || v.length < 3)
                            ? 'أدخل اسمك الكامل'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      _FormField(
                        controller: _phoneController,
                        label: 'رقم الهاتف',
                        hint: '05XXXXXXXX',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        validator: (v) => (v == null || v.length < 9)
                            ? 'رقم غير صحيح'
                            : null,
                        isLtr: true,
                      ),
                    ],
                  ),
                ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.08, end: 0),

                const SizedBox(height: 20),

                // ─── Safety Mode ─────────────────────────────────────────────
                GlassCard(
                  padding: const EdgeInsets.all(AppConstants.spacingL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'وضع الحماية',
                        style: AppTextStyles.titleMedium,
                        textDirection: TextDirection.rtl,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'يمكنك تغييره لاحقاً',
                        style: AppTextStyles.bodySmall,
                        textDirection: TextDirection.rtl,
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.end,
                        children: _modes.map((m) {
                          final selected = _selectedMode == m.value;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedMode = m.value),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primaryGlow
                                    : AppColors.bgCardAlt,
                                borderRadius: BorderRadius.circular(
                                    AppConstants.radiusFull),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.border,
                                  width: selected ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(m.labelAr,
                                      style: AppTextStyles.labelMedium.copyWith(
                                        color: selected
                                            ? AppColors.primary
                                            : AppColors.textSecondary,
                                      )),
                                  const SizedBox(width: 6),
                                  Icon(m.icon,
                                      size: 14,
                                      color: selected
                                          ? AppColors.primary
                                          : AppColors.textMuted),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ).animate(delay: 400.ms).fadeIn(),

                const SizedBox(height: 24),

                _PrimaryButton(
                  label: 'إنشاء الحساب',
                  isLoading: _isLoading,
                  onTap: _submit,
                ).animate(delay: 500.ms).fadeIn(),

                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: widget.onGoLogin,
                      child: Text(
                        'تسجيل الدخول',
                        style: AppTextStyles.labelLarge
                            .copyWith(color: AppColors.primary),
                      ),
                    ),
                    Text(
                      'لديك حساب بالفعل؟',
                      style: AppTextStyles.bodySmall,
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ).animate(delay: 600.ms).fadeIn(),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── OTP Verify Screen ────────────────────────────────────────────────────────
class OtpVerifyScreen extends StatefulWidget {
  final String phone;
  final VoidCallback onVerified;
  const OtpVerifyScreen({
    super.key,
    required this.phone,
    required this.onVerified,
  });

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  bool _isLoading = false;
  bool _hasError = false;
  int _resendSeconds = 60;

  String get _otp =>
      _controllers.map((c) => c.text).join();

  @override
  void initState() {
    super.initState();
    _startResendTimer();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => _focusNodes[0].requestFocus());
  }

  void _startResendTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() => _resendSeconds--);
      return _resendSeconds > 0;
    });
  }

  void _onDigitChanged(int index, String val) {
    if (val.length == 1 && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }
    if (val.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    if (_otp.length == 6) _verify();
  }

  Future<void> _verify() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    // TODO: Supabase verifyOtp
    await Future.delayed(const Duration(milliseconds: 1000));
    // Simulate success
    setState(() => _isLoading = false);
    widget.onVerified();
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    for (final f in _focusNodes) f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),

              // Back
              Align(
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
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
              ),

              const SizedBox(height: 40),

              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryGlow,
                  border: Border.all(
                      color: AppColors.primary.withOpacity(0.4), width: 2),
                ),
                child: const Icon(Icons.sms_rounded,
                    color: AppColors.primary, size: 38),
              ).animate().scale(curve: Curves.elasticOut),

              const SizedBox(height: 28),

              Text(
                'رمز التحقق',
                style: AppTextStyles.displaySmall,
                textDirection: TextDirection.rtl,
              ).animate(delay: 150.ms).fadeIn(),

              const SizedBox(height: 8),

              Text(
                'أرسلنا رمزاً من 6 أرقام إلى',
                style: AppTextStyles.bodyMedium,
                textDirection: TextDirection.rtl,
              ).animate(delay: 200.ms).fadeIn(),

              const SizedBox(height: 4),

              Text(
                '+213${widget.phone}',
                style: AppTextStyles.titleLarge.copyWith(
                    color: AppColors.primary),
                textDirection: TextDirection.ltr,
              ).animate(delay: 250.ms).fadeIn(),

              const SizedBox(height: 40),

              // ─── OTP Boxes ─────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(6, (i) {
                  return _OtpBox(
                    controller: _controllers[i],
                    focusNode: _focusNodes[i],
                    hasError: _hasError,
                    onChanged: (v) => _onDigitChanged(i, v),
                  );
                }),
              ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.1, end: 0),

              if (_hasError) ...[
                const SizedBox(height: 12),
                Text(
                  'رمز غير صحيح، حاول مجدداً',
                  style: AppTextStyles.labelMedium
                      .copyWith(color: AppColors.danger),
                  textDirection: TextDirection.rtl,
                ).animate().shake(),
              ],

              const SizedBox(height: 40),

              // ─── Verify Button ─────────────────────────────────────────────
              _PrimaryButton(
                label: 'تحقق',
                isLoading: _isLoading,
                onTap: _otp.length == 6 ? _verify : null,
              ).animate(delay: 400.ms).fadeIn(),

              const SizedBox(height: 24),

              // ─── Resend ────────────────────────────────────────────────────
              _resendSeconds > 0
                  ? Text(
                      'إعادة الإرسال خلال $_resendSeconds ثانية',
                      style: AppTextStyles.bodySmall,
                      textDirection: TextDirection.rtl,
                    )
                  : TextButton(
                      onPressed: () {
                        setState(() => _resendSeconds = 60);
                        _startResendTimer();
                      },
                      child: Text(
                        'إعادة إرسال الرمز',
                        style: AppTextStyles.labelLarge
                            .copyWith(color: AppColors.primary),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── OTP Box ─────────────────────────────────────────────────────────────────
class _OtpBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError;
  final ValueChanged<String> onChanged;

  const _OtpBox({
    required this.controller,
    required this.focusNode,
    required this.hasError,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: 56,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: AppTextStyles.headlineLarge,
        decoration: InputDecoration(
          counterText: '',
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusL),
            borderSide: BorderSide(
              color: hasError ? AppColors.danger : AppColors.border,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusL),
            borderSide: BorderSide(
              color: hasError ? AppColors.danger : AppColors.primary,
              width: 2,
            ),
          ),
          filled: true,
          fillColor: AppColors.bgCard,
        ),
        onChanged: onChanged,
      ),
    );
  }
}

// ─── Shared Widgets ───────────────────────────────────────────────────────────
class _AuthLogo extends StatelessWidget {
  final bool small;
  const _AuthLogo({this.small = false});

  @override
  Widget build(BuildContext context) {
    final size = small ? 64.0 : 88.0;
    return Column(
      children: [
        Container(
          width: size, height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primaryGlow,
            border: Border.all(
                color: AppColors.primary.withOpacity(0.4), width: 2),
            boxShadow: [
              BoxShadow(
                  color: AppColors.shadowGreen,
                  blurRadius: 30,
                  spreadRadius: 5),
            ],
          ),
          child: Icon(Icons.shield_rounded,
              color: AppColors.primary, size: size * 0.52),
        ),
        const SizedBox(height: 12),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                  text: 'LIM DZ ',
                  style: AppTextStyles.titleLarge.copyWith(fontSize: small ? 16 : 20)),
              TextSpan(
                  text: 'GUARDIAN',
                  style: AppTextStyles.titleLarge.copyWith(
                    fontSize: small ? 16 : 20,
                    color: AppColors.primary,
                  )),
            ],
          ),
        ),
      ],
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback? onTap;

  const _PrimaryButton({
    required this.label,
    required this.isLoading,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null && !isLoading;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: enabled
              ? AppColors.primaryGradient
              : const LinearGradient(
                  colors: [AppColors.surfaceLight, AppColors.surfaceLight]),
          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
          boxShadow: enabled
              ? [BoxShadow(color: AppColors.shadowGreen, blurRadius: 20)]
              : null,
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(
                  width: 22, height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.black, strokeWidth: 2.5),
                )
              : Text(
                  label,
                  style: AppTextStyles.titleLarge.copyWith(
                    color: enabled ? Colors.black : AppColors.textMuted,
                  ),
                ),
        ),
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  final TextEditingController controller;
  final String label, hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final bool isLtr;

  const _FormField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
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
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
          style: AppTextStyles.bodyLarge,
          validator: validator,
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
