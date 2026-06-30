import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants.dart';
import '../../../data/api_service.dart';

const _bg = AppColors.bg;
const _surface = AppColors.surface;
const _card = AppColors.card;
const _primary = AppColors.primary;
const _secondary = AppColors.secondary;
const _accent = AppColors.accent;
const _border = AppColors.border;
const _textPrimary = AppColors.textPrimary;
const _textSecondary = AppColors.textSecondary;
const _textHint = AppColors.textHint;
const _riskLow = AppColors.riskLow;
const _riskModerate = AppColors.riskModerate;
const _riskHigh = AppColors.riskHigh;
const _riskCritical = AppColors.riskCritical;
const _dogGold = AppColors.dogGold;
const _catPurple = AppColors.catPurple;

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});
  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<_Msg> _messages = [];
  bool _typing = false;

  static const _quickQuestions = [
    'My dog is vomiting 🐶',
    'Cat not eating 2 days 🐱',
    'Dog scratching excessively',
    'Puppy vaccination schedule',
    'Cat has runny eyes',
    'Dog limping suddenly',
  ];

  @override
  void initState() {
    super.initState();
    _messages.add(_Msg(role: 'assistant', text: '🐾 Hi! I\'m PawCare AI, your intelligent pet health assistant.\n\nI can help with questions about your dog or cat — symptoms, nutrition, behaviour, vaccinations, and more.\n\nHow can I help you today?'));
  }

  Future<void> _send([String? msg]) async {
    final text = msg ?? _ctrl.text.trim();
    if (text.isEmpty || _typing) return;
    _ctrl.clear();
    setState(() { _messages.add(_Msg(role: 'user', text: text)); _typing = true; });
    _scrollDown();
    try {
      final history = _messages.where((m) => m.role != 'typing').map((m) => {'role': m.role, 'message': m.text}).toList();
      final res = await ApiService().chat(text, history: history.take(10).toList());
      if (res['success'] == true) setState(() => _messages.add(_Msg(role: 'assistant', text: res['data']['reply'] ?? '')));
    } catch (e) {
      setState(() => _messages.add(_Msg(role: 'assistant', text: '⚠️ Connection error. Please check if the server is running.')));
    } finally {
      if (mounted) setState(() => _typing = false);
      _scrollDown();
    }
  }

  void _scrollDown() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  void _clearChat() {
    setState(() {
      _messages.clear();
      _messages.add(_Msg(role: 'assistant', text: '🐾 Chat cleared! How can I help you with your pet today?'));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 30, height: 30, decoration: BoxDecoration(color: _accent.withOpacity(0.15), shape: BoxShape.circle), child: const Center(child: Text('🤖', style: TextStyle(fontSize: 16)))),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('PawCare AI', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            Text('Pet Health Assistant', style: TextStyle(color: _textHint, fontSize: 10)),
          ]),
        ]),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: _textHint, size: 20),
            onPressed: _clearChat,
            tooltip: 'Clear chat',
          ),
        ],
      ),
      body: Column(
        children: [
          // Quick questions (shown only on first message)
          if (_messages.length <= 1) Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            decoration: BoxDecoration(color: _surface, border: Border(bottom: BorderSide(color: _border))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Quick questions:', style: TextStyle(color: _textSecondary, fontSize: 11, fontWeight: FontWeight.w500)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6, runSpacing: 5,
                children: _quickQuestions.map((q) => GestureDetector(
                  onTap: () => _send(q),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: _accent.withOpacity(0.08), borderRadius: BorderRadius.circular(16), border: Border.all(color: _accent.withOpacity(0.3))),
                    child: Text(q, style: TextStyle(color: _accent, fontSize: 12)),
                  ),
                )).toList(),
              ),
            ]),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length + (_typing ? 1 : 0),
              itemBuilder: (_, i) {
                if (_typing && i == _messages.length) return const _TypingIndicator();
                return _BubbleWidget(msg: _messages[i]);
              },
            ),
          ),
          // Input
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
            decoration: BoxDecoration(color: _surface, border: Border(top: BorderSide(color: _border))),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  style: TextStyle(color: _textPrimary, fontSize: 14),
                  maxLines: 4, minLines: 1,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: 'Ask about your dog or cat...',
                    hintStyle: TextStyle(color: _textHint, fontSize: 13),
                    filled: true,
                    fillColor: _card,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: _border)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: _border)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: _accent, width: 1.5)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _send,
                child: Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [_accent, _accent.withOpacity(0.7)]),
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: _accent.withOpacity(0.3), blurRadius: 8)],
                  ),
                  child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _Msg {
  final String role, text;
  _Msg({required this.role, required this.text});
}

class _BubbleWidget extends StatelessWidget {
  final _Msg msg;
  const _BubbleWidget({required this.msg});

  @override
  Widget build(BuildContext context) {
    final isUser = msg.role == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () {
          Clipboard.setData(ClipboardData(text: msg.text));
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: const Text('Copied to clipboard'), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 1), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
          );
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
          decoration: BoxDecoration(
            color: isUser ? _accent.withOpacity(0.18) : _card,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18), topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isUser ? 18 : 4),
              bottomRight: Radius.circular(isUser ? 4 : 18),
            ),
            border: Border.all(color: isUser ? _accent.withOpacity(0.35) : _border),
          ),
          child: Text(msg.text, style: TextStyle(color: isUser ? _accent : _textPrimary, fontSize: 14, height: 1.5)),
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18), bottomRight: Radius.circular(18), bottomLeft: Radius.circular(4)),
        border: Border.all(color: _border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.smart_toy_rounded, color: _accent, size: 14),
        const SizedBox(width: 8),
        Text('AI is thinking...', style: TextStyle(color: _textSecondary, fontSize: 13)),
        const SizedBox(width: 8),
        SizedBox(height: 14, width: 14, child: CircularProgressIndicator(color: _accent, strokeWidth: 1.5)),
      ]),
    ),
  );
}
