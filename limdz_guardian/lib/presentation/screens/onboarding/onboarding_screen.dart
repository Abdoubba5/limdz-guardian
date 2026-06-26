import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_text_styles.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onDone;
  const OnboardingScreen({super.key, required this.onDone});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const _pages = [
    _OnboardingPage(
      icon: Icons.shield_rounded,
      iconColor: AppColors.primary,
      titleAr: 'حمايتك أولويتنا',
      subtitleAr:
          'تطبيق LIM DZ Guardian مصمم خصيصاً لحماية المواطنين الجزائريين في كل وقت ومكان',
      bgGlow: AppColors.primary,
    ),
    _OnboardingPage(
      icon: Icons.sos_rounded,
      iconColor: AppColors.danger,
      titleAr: 'زر طوارئ بضغطة واحدة',
      subtitleAr:
          'اضغط مطولاً على زر SOS لإرسال موقعك وصورتك وتسجيل صوتي فوري إلى جهات اتصالك الموثوقة',
      bgGlow: AppColors.danger,
    ),
    _OnboardingPage(
      icon: Icons.people_rounded,
      iconColor: AppColors.info,
      titleAr: 'تتبع عائلتك في الوقت الحقيقي',
      subtitleAr:
          'أنشئ دوائر عائلية وتابع مواقع أحبائك مع تنبيهات الوصول والمناطق الآمنة',
      bgGlow: AppColors.info,
    ),
    _OnboardingPage(
      icon: Icons.medical_information_rounded,
      iconColor: AppColors.warning,
      titleAr: 'بطاقة طبية ذكية',
      subtitleAr:
          'احفظ معلوماتك الطبية وأنشئ رمز QR يمكن لفرق الإسعاف مسحه في حالات الطوارئ',
      bgGlow: AppColors.warning,
    ),
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      widget.onDone();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      body: Stack(
        children: [
          // ─── Pages ─────────────────────────────────────────────────────────
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (_, i) => _OnboardingPageView(page: _pages[i]),
          ),

          // ─── Skip ──────────────────────────────────────────────────────────
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 20,
            child: TextButton(
              onPressed: widget.onDone,
              child: Text(
                'تخطي',
                style: AppTextStyles.labelLarge.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),

          // ─── Bottom controls ───────────────────────────────────────────────
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 40,
            left: 24,
            right: 24,
            child: Column(
              children: [
                // Dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _pages.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == i ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _currentPage == i
                            ? AppColors.primary
                            : AppColors.border,
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusFull),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Button
                GestureDetector(
                  onTap: _nextPage,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: _currentPage == _pages.length - 1
                          ? AppColors.primaryGradient
                          : const LinearGradient(
                              colors: [AppColors.surfaceMedium, AppColors.surfaceLight],
                            ),
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusFull),
                      boxShadow: _currentPage == _pages.length - 1
                          ? [
                              BoxShadow(
                                color: AppColors.shadowGreen,
                                blurRadius: 24,
                                spreadRadius: 2,
                              )
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        _currentPage == _pages.length - 1
                            ? 'ابدأ الآن'
                            : 'التالي',
                        style: AppTextStyles.titleLarge.copyWith(
                          color: _currentPage == _pages.length - 1
                              ? Colors.black
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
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

// ─── Page Data Model ─────────────────────────────────────────────────────────
class _OnboardingPage {
  final IconData icon;
  final Color iconColor;
  final String titleAr;
  final String subtitleAr;
  final Color bgGlow;

  const _OnboardingPage({
    required this.icon,
    required this.iconColor,
    required this.titleAr,
    required this.subtitleAr,
    required this.bgGlow,
  });
}

// ─── Page View Widget ─────────────────────────────────────────────────────────
class _OnboardingPageView extends StatelessWidget {
  final _OnboardingPage page;
  const _OnboardingPageView({required this.page});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 60),

          // Icon with glow
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: page.iconColor.withOpacity(0.1),
              border: Border.all(
                color: page.iconColor.withOpacity(0.3),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: page.iconColor.withOpacity(0.25),
                  blurRadius: 50,
                  spreadRadius: 15,
                ),
              ],
            ),
            child: Icon(page.icon, color: page.iconColor, size: 70),
          )
              .animate()
              .scale(duration: 500.ms, curve: Curves.elasticOut)
              .fadeIn(duration: 400.ms),

          const SizedBox(height: 48),

          Text(
            page.titleAr,
            style: AppTextStyles.displaySmall,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
          )
              .animate(delay: 150.ms)
              .fadeIn(duration: 500.ms)
              .slideY(begin: 0.15, end: 0),

          const SizedBox(height: 16),

          Text(
            page.subtitleAr,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textSecondary,
              height: 1.8,
            ),
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
          )
              .animate(delay: 250.ms)
              .fadeIn(duration: 500.ms)
              .slideY(begin: 0.1, end: 0),
        ],
      ),
    );
  }
}
