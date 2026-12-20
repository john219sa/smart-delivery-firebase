import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/features/assistant/application/assistant_providers.dart';
import 'package:smart_delivery/features/assistant/data/assistant_service.dart';

/// الزرار العايم اللي بيفتح شات المساعد
class AssistantButton extends StatelessWidget {
  const AssistantButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'مساعد الأكل',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: AppGradients.button,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withAlpha(110),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.auto_awesome_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),
    );
  }
}

Future<void> showAssistantSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: const FractionallySizedBox(
        heightFactor: 0.88,
        child: _AssistantSheet(),
      ),
    ),
  );
}

class _Msg {
  const _Msg._(this.text, this.isUser, this.isError, this.suggestions);

  factory _Msg.user(String text) => _Msg._(text, true, false, const []);
  factory _Msg.bot(
    String text, {
    List<AssistantSuggestion> suggestions = const [],
  }) => _Msg._(text, false, false, suggestions);
  factory _Msg.error(String text) => _Msg._(text, false, true, const []);

  final String text;
  final bool isUser;
  final bool isError;
  final List<AssistantSuggestion> suggestions;
}

const _quickPrompts = [
  'معايا 50 جنيه أكل إيه؟',
  'نفسي في وجبة فيها فراخ',
  'عايز حاجة حلوة',
  'أكل صحي وخفيف',
];

class _AssistantSheet extends ConsumerStatefulWidget {
  const _AssistantSheet();

  @override
  ConsumerState<_AssistantSheet> createState() => _AssistantSheetState();
}

class _AssistantSheetState extends ConsumerState<_AssistantSheet> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final List<_Msg> _messages = [
    _Msg.bot(
      'أهلاً! أنا مساعد وصلت 👋\nقوللي نفسك في إيه أو معاك كام، وأنا أرشحلك أنسب الوجبات من المنيو.',
    ),
  ];
  bool _loading = false;

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _loading) return;
    _controller.clear();
    setState(() {
      _messages.add(_Msg.user(text));
      _loading = true;
    });
    _scrollToEnd();

    try {
      final reply = await ref.read(assistantServiceProvider).ask(text);
      if (!mounted) return;
      setState(
        () =>
            _messages.add(_Msg.bot(reply.text, suggestions: reply.suggestions)),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _messages.add(_Msg.error(e.message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
    _scrollToEnd();
  }

  void _openRestaurant(AssistantItem item) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push('/customer/restaurant/${item.restaurantId}');
  }

  @override
  Widget build(BuildContext context) {
    // بنراقب الـ provider عشان نفس الجلسة تفضل عايشة طول ما الشات مفتوح
    ref.watch(assistantServiceProvider);

    final showQuickPrompts = _messages.length == 1 && !_loading;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: AppGradients.button),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('مساعد وصلت', style: AppText.title(18)),
                        Text(
                          'بيقترح من المنيو الحالي بس',
                          style: AppText.body(12.5),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                children: [
                  for (final m in _messages)
                    _MessageBlock(msg: m, onOpen: _openRestaurant),
                  if (_loading) const _TypingBubble(),
                ],
              ),
            ),
            if (showQuickPrompts)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final p in _quickPrompts)
                      GestureDetector(
                        onTap: () => _send(p),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            p,
                            style: AppText.body(
                              13,
                              color: AppColors.text,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      enabled: !_loading,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      cursorColor: AppColors.primary,
                      style: AppText.body(
                        15,
                        color: AppColors.text,
                        weight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        hintText: 'اكتب هنا... مثلاً: معايا 50 جنيه',
                        hintStyle: AppText.body(
                          14,
                          color: const Color(0xFF9C9086),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(26),
                          borderSide: const BorderSide(
                            color: Color(0xFFE8D9C8),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(26),
                          borderSide: const BorderSide(
                            color: Color(0xFFE8D9C8),
                          ),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(26),
                          borderSide: const BorderSide(
                            color: Color(0xFFE8D9C8),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(26),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.8,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _loading ? null : () => _send(_controller.text),
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: _loading
                            ? null
                            : const LinearGradient(colors: AppGradients.button),
                        color: _loading ? AppColors.border : null,
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBlock extends StatelessWidget {
  const _MessageBlock({required this.msg, required this.onOpen});

  final _Msg msg;
  final void Function(AssistantItem item) onOpen;

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width * 0.8;

    final Color bubbleColor;
    final Color textColor;
    if (msg.isUser) {
      bubbleColor = AppColors.primary;
      textColor = Colors.white;
    } else if (msg.isError) {
      bubbleColor = AppColors.error.withAlpha(28);
      textColor = AppColors.error;
    } else {
      bubbleColor = Colors.white;
      textColor = AppColors.text;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: msg.isUser
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        children: [
          if (msg.text.isNotEmpty)
            Container(
              constraints: BoxConstraints(maxWidth: maxWidth),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: msg.isUser || msg.isError
                    ? const []
                    : [
                        BoxShadow(
                          color: const Color(0xFF8A5A2B).withAlpha(20),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
              ),
              child: Text(
                msg.text,
                style: AppText.body(
                  14.5,
                  color: textColor,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          for (final s in msg.suggestions)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth + 40),
                child: _SuggestionCard(
                  suggestion: s,
                  onTap: () => onOpen(s.item),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.suggestion, required this.onTap});

  final AssistantSuggestion suggestion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final item = suggestion.item;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primary.withAlpha(70)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: AppText.title(15.5)),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.storefront_rounded,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          item.restaurantName,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            12.5,
                            color: AppColors.text,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (suggestion.reason.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(suggestion.reason, style: AppText.body(12.5)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  egp(item.price),
                  style: AppText.title(15, color: AppColors.primaryDark),
                ),
                const SizedBox(height: 4),
                const Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'بفكر...',
              style: AppText.body(
                13.5,
                color: AppColors.textMuted,
                weight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
