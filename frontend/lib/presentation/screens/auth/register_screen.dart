import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  bool _agree = false;
  String? _error;

  Future<void> _register() async {
    if (_nameCtrl.text.isEmpty || _emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = 'All fields are required'); return;
    }
    if (_passCtrl.text.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters'); return;
    }
    if (!_agree) {
      setState(() => _error = 'Please agree to the terms to continue'); return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final res = await ApiService().register(_nameCtrl.text.trim(), _emailCtrl.text.trim(), _passCtrl.text);
      if (res['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', res['data']['token']);
        await prefs.setString('user_name', res['data']['user']['name']);
        if (mounted) context.go('/home');
      } else {
        setState(() => _error = res['message'] ?? 'Registration failed');
      }
    } catch (e) {
      setState(() => _error = 'Connection error. Is the server running?');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(backgroundColor: _bg, elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              // Header
              Row(children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: _primary.withOpacity(0.12), shape: BoxShape.circle, border: Border.all(color: _primary.withOpacity(0.3))),
                  child: const Center(child: Text('🐾', style: TextStyle(fontSize: 20))),
                ),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Create Account', style: TextStyle(color: _textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
                  Text('Join PawCare AI today', style: TextStyle(color: _textSecondary, fontSize: 13)),
                ]),
              ]),
              const SizedBox(height: 28),

              // Benefits row
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: _primary.withOpacity(0.07), borderRadius: BorderRadius.circular(14), border: Border.all(color: _primary.withOpacity(0.2))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _BenefitItem('🩺', 'Health Triage'),
                    _BenefitItem('📷', 'AI Scan'),
                    _BenefitItem('🤖', 'AI Chat'),
                    _BenefitItem('💉', 'Vaccines'),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: _riskCritical.withOpacity(0.12), borderRadius: BorderRadius.circular(12), border: Border.all(color: _riskCritical.withOpacity(0.4))),
                  child: Row(children: [
                    Icon(Icons.error_outline, color: _riskCritical, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_error!, style: TextStyle(color: _riskCritical, fontSize: 13))),
                  ]),
                ),
                const SizedBox(height: 16),
              ],

              TextField(
                controller: _nameCtrl,
                style: TextStyle(color: _textPrimary),
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline, color: _textHint, size: 20),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                style: TextStyle(color: _textPrimary),
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: Icon(Icons.email_outlined, color: _textHint, size: 20),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _passCtrl,
                obscureText: _obscure,
                style: TextStyle(color: _textPrimary),
                decoration: InputDecoration(
                  labelText: 'Password (min. 6 chars)',
                  prefixIcon: Icon(Icons.lock_outline, color: _textHint, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: _textHint, size: 20),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Terms agreement
              GestureDetector(
                onTap: () => setState(() => _agree = !_agree),
                child: Row(children: [
                  Container(
                    width: 22, height: 22,
                    decoration: BoxDecoration(
                      color: _agree ? _primary.withOpacity(0.15) : _surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _agree ? _primary : _border, width: 1.5),
                    ),
                    child: _agree ? Icon(Icons.check, color: _primary, size: 14) : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: RichText(
                    text: TextSpan(
                      style: TextStyle(color: _textSecondary, fontSize: 12),
                      children: [
                        const TextSpan(text: 'I agree that PawCare AI provides '),
                        TextSpan(text: 'educational guidance only', style: TextStyle(color: _primary, fontWeight: FontWeight.w600)),
                        const TextSpan(text: ', not professional veterinary advice.'),
                      ],
                    ),
                  )),
                ]),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary, foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _loading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Create My Account 🐾', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: GestureDetector(
                  onTap: () => context.pop(),
                  child: RichText(
                    text: TextSpan(
                      text: 'Already have an account? ',
                      style: TextStyle(color: _textSecondary, fontSize: 14),
                      children: [TextSpan(text: 'Sign In', style: TextStyle(color: _primary, fontWeight: FontWeight.bold))],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _BenefitItem extends StatelessWidget {
  final String emoji, label;
  const _BenefitItem(this.emoji, this.label);
  @override
  Widget build(BuildContext context) => Column(children: [
    Text(emoji, style: const TextStyle(fontSize: 22)),
    const SizedBox(height: 4),
    Text(label, style: TextStyle(color: _textSecondary, fontSize: 10)),
  ]);
}
