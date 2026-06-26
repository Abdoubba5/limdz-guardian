import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../widgets/common/glass_card.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _inputController = TextEditingController();
  final List<_ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _showSuggestions = true;

  late AnimationController _typingController;

  static const _quickSuggestions = [
    '🩸 إسعافات أولية للنزيف',
    '🔥 ماذا أفعل عند الحريق؟',
    '⚡ كيف أتصرف في الزلزال؟',
    '🚗 حادث مروري — خطوات الإسعاف',
    '💊 تسمم غذائي — ماذا أفعل؟',
    '🌊 الفيضانات — كيف أحمي نفسي؟',
  ];

  @override
  void initState() {
    super.initState();
    _typingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();

    // Welcome message
    _messages.add(_ChatMessage(
      text: 'مرحباً! أنا مساعدك الذكي للسلامة 🛡️\n\nيمكنني مساعدتك في:\n• الإسعافات الأولية\n• إرشادات الطوارئ\n• نصائح السلامة\n• التعامل مع الكوارث الطبيعية\n\nكيف يمكنني مساعدتك؟',
      isUser: false,
      time: DateTime.now(),
    ));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _inputController.dispose();
    _typingController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    HapticFeedback.lightImpact();

    setState(() {
      _messages.add(_ChatMessage(
        text: text.trim(),
        isUser: true,
        time: DateTime.now(),
      ));
      _isLoading = true;
      _showSuggestions = false;
      _inputController.clear();
    });

    _scrollToBottom();

    try {
      final response = await _callClaudeApi(text.trim());
      if (mounted) {
        setState(() {
          _messages.add(_ChatMessage(
            text: response,
            isUser: false,
            time: DateTime.now(),
          ));
          _isLoading = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.add(_ChatMessage(
            text: 'عذراً، حدث خطأ في الاتصال. تحقق من الإنترنت وأعد المحاولة.',
            isUser: false,
            time: DateTime.now(),
            isError: true,
          ));
          _isLoading = false;
        });
      }
    }
  }

  Future<String> _callClaudeApi(String userMessage) async {
    // ─── Direct Anthropic API call ─────────────────────────────────────────
    // In production: route through your Supabase Edge Function
    // to keep API key secure — never hardcode in mobile app
    //
    // Example Edge Function endpoint:
    // POST https://YOUR_PROJECT.supabase.co/functions/v1/ai-assistant
    // Body: { "message": userMessage, "language": "ar" }

    // For now: mock intelligent responses
    await Future.delayed(const Duration(milliseconds: 1500));
    return _getMockResponse(userMessage);
  }

  String _getMockResponse(String message) {
    final msg = message.toLowerCase();

    if (msg.contains('نزيف') || msg.contains('دم') || msg.contains('جرح')) {
      return '''🩸 **إسعافات النزيف — خطوات فورية:**

**1. اضغط على الجرح**
• استخدم قماشاً نظيفاً أو ضمادة
• اضغط بقوة ثابتة لمدة 10-15 دقيقة
• لا ترفع الضغط للتحقق

**2. ارفع العضو المصاب**
• إذا كان في اليد أو القدم، ارفعه فوق مستوى القلب

**3. لا تزل الجسم الغريب**
• إذا كان هناك شيء مغروز، اضغط من الجانبين فقط

**4. اتصل بالإسعاف فوراً: 15**
إذا كان النزيف شديداً أو لم يتوقف بعد 15 دقيقة

⚠️ **علامات خطر تستوجب الإسعاف الفوري:**
النزيف لا يتوقف | الدم أحمر فاتح يتدفق بقوة | الشخص يفقد الوعي''';
    }

    if (msg.contains('حريق') || msg.contains('نار') || msg.contains('حرق')) {
      return '''🔥 **التصرف عند الحريق:**

**إذا كنت داخل مبنى:**
1. اخرج فوراً — لا تأخذ أشياءك
2. أغلق الأبواب خلفك (يبطئ انتشار النار)
3. إذا كان الدخان كثيفاً — انبطح وزحف
4. لمس الباب قبل فتحه — إذا كان ساخناً لا تفتحه
5. اجتمع في نقطة التجمع خارج المبنى

**إذا اشتعلت ملابسك:**
🛑 توقف — انبطح — تدحرج

**لا تستخدم المصعد أبداً**

**اتصل بالمطافئ: 14**

هل تحتاج إرشادات لحالة معينة؟''';
    }

    if (msg.contains('زلزال') || msg.contains('هزة')) {
      return '''⚡ **التصرف أثناء الزلزال:**

**أثناء الهزة:**
• اجلس تحت طاولة متينة أو بجانب حائط داخلي
• ابتعد عن النوافذ والأشياء التي قد تسقط
• إذا كنت في الشارع: ابتعد عن المباني والأعمدة

**بعد الهزة:**
• انتظر — قد تأتي هزات ارتدادية
• افحص نفسك وأفراد عائلتك
• افتح الأبواب قبل التحرك (قد تنحشر)
• لا تشعل النار — قد يكون هناك تسرب غاز
• اخرج من المبنى بهدوء

**إذا كنت محاصراً:**
• اضرب على أنابيب أو جدار لإعلام الإنقاذ
• لا تصرخ كثيراً لتجنب استنشاق الغبار

**رقم الطوارئ المدنية: 021 71 14 14**''';
    }

    if (msg.contains('حادث') || msg.contains('سيارة') || msg.contains('مروري')) {
      return '''🚗 **حادث مروري — خطوات فورية:**

**1. قيّم الوضع بأمان**
• أوقف سيارتك بعيداً عن الحادث
• شغّل الأضواء التحذيرية
• ضع مثلث التحذير

**2. اتصل بالطوارئ**
• شرطة: 17
• إسعاف: 15

**3. المصابون**
• لا تحرك المصاب إلا إذا كان في خطر فوري
• تحقق من التنفس
• أوقف النزيف بالضغط
• دفئه وطمئنه حتى وصول الإسعاف

**4. لا تفعل:**
• لا تحرك من يشتكي من الرقبة أو الظهر
• لا تعطه طعاماً أو شراباً
• لا تترك المكان قبل وصول الشرطة

هل تحتاج تفاصيل لحالة معينة؟''';
    }

    if (msg.contains('تسمم') || msg.contains('سم') || msg.contains('غذاء')) {
      return '''💊 **التسمم الغذائي — خطوات الإسعاف:**

**الأعراض:** غثيان | قيء | إسهال | مغص | حمى

**ماذا تفعل:**
1. **اشرب ماء كثيراً** — لتعويض السوائل المفقودة
2. **لا تأكل** حتى يهدأ المعدة
3. **الراحة التامة**

**اتصل بالطوارئ فوراً إذا:**
⚠️ القيء لا يتوقف بعد 24 ساعة
⚠️ دم في القيء أو البراز
⚠️ الضحية طفل أو كبير في السن
⚠️ ابتلاع مواد كيميائية

**في حالة ابتلاع مادة سامة:**
• لا تحاول إحداث القيء
• اتصل بالإسعاف: 15 فوراً
• أحضر عبوة المادة للمستشفى''';
    }

    // Default helpful response
    return '''شكراً على سؤالك 🛡️

أنا مساعد السلامة الذكي، متخصص في:
• **الإسعافات الأولية** — نزيف، كسور، حروق
• **حالات الطوارئ** — حريق، زلزال، فيضان
• **الإرشادات الطبية** — تسمم، إغماء، ضربة شمس
• **السلامة الشخصية** — نصائح يومية

هل يمكنك توضيح سؤالك أكثر؟ سأقدم لك إرشادات دقيقة ومفصلة.

**أرقام الطوارئ الجزائرية:**
🚔 شرطة: **17** | 🚑 إسعاف: **15** | 🚒 مطافئ: **14**''';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Column(
                children: [
                  Expanded(child: _buildMessages()),
                  if (_showSuggestions && _messages.length <= 1)
                    _buildSuggestions(),
                  _buildInput(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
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
          const SizedBox(width: 12),
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: AppColors.shadowGreen, blurRadius: 12)],
            ),
            child: const Icon(Icons.smart_toy_rounded,
                color: Colors.black, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('مساعد السلامة', style: AppTextStyles.titleLarge),
                Row(
                  children: [
                    Container(
                      width: 7, height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text('متاح دائماً',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.success)),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _messages.clear();
                _messages.add(_ChatMessage(
                  text: 'تم بدء محادثة جديدة 🛡️\nكيف يمكنني مساعدتك؟',
                  isUser: false,
                  time: DateTime.now(),
                ));
                _showSuggestions = true;
              });
            },
            child: Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.refresh_rounded,
                  color: AppColors.textSecondary, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessages() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      physics: const BouncingScrollPhysics(),
      itemCount: _messages.length + (_isLoading ? 1 : 0),
      itemBuilder: (_, i) {
        if (i == _messages.length) return _TypingIndicator();
        final msg = _messages[i];
        return _MessageBubble(message: msg)
            .animate()
            .fadeIn(duration: 300.ms)
            .slideY(begin: 0.1, end: 0);
      },
    );
  }

  Widget _buildSuggestions() {
    return Container(
      height: 90,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _quickSuggestions.length,
        itemBuilder: (_, i) {
          return GestureDetector(
            onTap: () => _sendMessage(_quickSuggestions[i]),
            child: Container(
              margin: const EdgeInsets.only(left: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(AppConstants.radiusL),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _quickSuggestions[i],
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textPrimary),
                    textDirection: TextDirection.rtl,
                  ),
                ],
              ),
            ).animate(delay: Duration(milliseconds: i * 60)).fadeIn().slideX(begin: 0.1, end: 0),
          );
        },
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.divider)),
        color: AppColors.bgBase,
      ),
      child: Row(
        children: [
          // Send button
          GestureDetector(
            onTap: () => _sendMessage(_inputController.text),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 48, height: 48,
              decoration: BoxDecoration(
                gradient: _inputController.text.trim().isNotEmpty
                    ? AppColors.primaryGradient
                    : const LinearGradient(
                        colors: [AppColors.bgCard, AppColors.bgCard]),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _inputController.text.trim().isNotEmpty
                      ? AppColors.primary
                      : AppColors.border,
                ),
                boxShadow: _inputController.text.trim().isNotEmpty
                    ? [BoxShadow(color: AppColors.shadowGreen, blurRadius: 12)]
                    : null,
              ),
              child: Icon(
                Icons.send_rounded,
                color: _inputController.text.trim().isNotEmpty
                    ? Colors.black
                    : AppColors.textMuted,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Text field
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(AppConstants.radiusXL),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _inputController,
                textDirection: TextDirection.rtl,
                maxLines: 4,
                minLines: 1,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textPrimary),
                onChanged: (_) => setState(() {}),
                onSubmitted: _sendMessage,
                decoration: InputDecoration(
                  hintText: 'اسأل عن السلامة والإسعافات الأولية...',
                  hintStyle: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textMuted),
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Message Bubble ───────────────────────────────────────────────────────────
class _MessageBubble extends StatelessWidget {
  final _ChatMessage message;
  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (isUser) const SizedBox(width: 44),

          Flexible(
            child: Column(
              crossAxisAlignment: isUser
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  decoration: BoxDecoration(
                    gradient: isUser
                        ? AppColors.primaryGradient
                        : null,
                    color: isUser
                        ? null
                        : message.isError
                            ? AppColors.danger.withOpacity(0.1)
                            : AppColors.bgCard,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isUser ? 4 : 18),
                      bottomRight: Radius.circular(isUser ? 18 : 4),
                    ),
                    border: isUser
                        ? null
                        : Border.all(
                            color: message.isError
                                ? AppColors.danger.withOpacity(0.3)
                                : AppColors.glassBorder,
                          ),
                    boxShadow: isUser
                        ? [BoxShadow(color: AppColors.shadowGreen, blurRadius: 12)]
                        : null,
                  ),
                  child: Text(
                    message.text,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: isUser ? Colors.black : AppColors.textPrimary,
                      height: 1.6,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(message.time),
                  style: AppTextStyles.labelSmall,
                ),
              ],
            ),
          ),

          if (!isUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                gradient: message.isError
                    ? null
                    : AppColors.primaryGradient,
                color: message.isError ? AppColors.danger.withOpacity(0.2) : null,
                shape: BoxShape.circle,
              ),
              child: Icon(
                message.isError
                    ? Icons.error_outline_rounded
                    : Icons.smart_toy_rounded,
                color: message.isError ? AppColors.danger : Colors.black,
                size: 16,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatTime(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

// ─── Typing Indicator ─────────────────────────────────────────────────────────
class _TypingIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(4),
              ),
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) {
                return Container(
                  width: 7, height: 7,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                )
                    .animate(onPlay: (c) => c.repeat())
                    .fadeIn(delay: Duration(milliseconds: i * 180))
                    .then()
                    .fadeOut(duration: 400.ms);
              }),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.smart_toy_rounded,
                color: Colors.black, size: 16),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 200.ms);
  }
}

// ─── Data Model ───────────────────────────────────────────────────────────────
class _ChatMessage {
  final String text;
  final bool isUser;
  final DateTime time;
  final bool isError;

  _ChatMessage({
    required this.text,
    required this.isUser,
    required this.time,
    this.isError = false,
  });
}
