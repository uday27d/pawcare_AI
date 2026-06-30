import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants.dart';
import '../../../data/api_service.dart';
import '../../../../main.dart';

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
const _riskCritical = AppColors.riskCritical;
const _dogGold = AppColors.dogGold;
const _catPurple = AppColors.catPurple;

class ProfileScreen extends StatefulWidget {
  final AuthNotifier authNotifier;
  const ProfileScreen({super.key, required this.authNotifier});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = '';
  String _email = '';
  int _petCount = 0;
  int _assessmentCount = 0;
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _name = prefs.getString('user_name') ?? '';
      _email = prefs.getString('user_email') ?? '';

      final petsRes = await ApiService().getPets();
      if (petsRes['success'] == true) _petCount = (petsRes['data'] as List).length;

      final asRes = await ApiService().getAssessments();
      if (asRes['success'] == true) _assessmentCount = (asRes['data'] as List).length;
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Sign Out?', style: TextStyle(color: _textPrimary)),
        content: Text('You will be returned to the login screen.', style: TextStyle(color: _textSecondary, fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancel', style: TextStyle(color: _textSecondary))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: _riskCritical, foregroundColor: Colors.white),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    widget.authNotifier.logout(); // ← this triggers the router to redirect to /login
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: _loading
          ? Center(child: CircularProgressIndicator(color: _primary))
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 200,
                  pinned: true,
                  backgroundColor: _bg,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [_primary.withOpacity(0.25), _primary.withOpacity(0.05), _bg], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                      ),
                      child: SafeArea(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 80, height: 80,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [_primary, _primary.withOpacity(0.7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white.withOpacity(0.2), width: 2),
                                boxShadow: [BoxShadow(color: _primary.withOpacity(0.4), blurRadius: 20)],
                              ),
                              child: Center(
                                child: Text(
                                  _name.isNotEmpty ? _name[0].toUpperCase() : '?',
                                  style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(_name, style: TextStyle(color: _textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
                            if (_email.isNotEmpty) Text(_email, style: TextStyle(color: _textSecondary, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([

                      // Stats
                      Row(children: [
                        Expanded(child: _StatCard(value: '$_petCount', label: 'Pets Registered', icon: Icons.pets_rounded, color: _primary)),
                        const SizedBox(width: 10),
                        Expanded(child: _StatCard(value: '$_assessmentCount', label: 'Health Checks', icon: Icons.monitor_heart_outlined, color: _accent)),
                      ]),
                      const SizedBox(height: 20),

                      // Account section
                      _SectionHeader('Account'),
                      const SizedBox(height: 8),
                      _SettingsTile(icon: Icons.person_outline_rounded, label: 'Full Name', value: _name, color: _primary),
                      _SettingsTile(icon: Icons.email_outlined, label: 'Email', value: _email.isEmpty ? 'Not set' : _email, color: _accent),
                      const SizedBox(height: 20),

                      // App section
                      _SectionHeader('App'),
                      const SizedBox(height: 8),
                      _SettingsTile(icon: Icons.info_outline_rounded, label: 'App Version', value: '2.0.0', color: _textHint),
                      _SettingsTile(icon: Icons.pets_rounded, label: 'Supported Species', value: 'Dogs & Cats only', color: _dogGold),
                      _SettingsTile(icon: Icons.smart_toy_outlined, label: 'AI Engine', value: 'Gemini 2.0 Flash', color: _catPurple),
                      const SizedBox(height: 20),

                      // Disclaimer card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _accent.withOpacity(0.07),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _accent.withOpacity(0.25)),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Icon(Icons.verified_outlined, color: _accent, size: 18),
                            const SizedBox(width: 8),
                            Text('About PawCare AI', style: TextStyle(color: _accent, fontWeight: FontWeight.bold, fontSize: 13)),
                          ]),
                          const SizedBox(height: 8),
                          Text(
                            'PawCare AI provides AI-assisted health assessments and guidance for dogs and cats. All results are for educational purposes only and do not replace professional veterinary care.',
                            style: TextStyle(color: _textSecondary, fontSize: 12, height: 1.5),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 20),

                      // Logout button
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _logout,
                          icon: Icon(Icons.logout_rounded, color: _riskCritical, size: 18),
                          label: Text('Sign Out', style: TextStyle(color: _riskCritical, fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: _riskCritical.withOpacity(0.5)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(child: Text('Built with ❤️ for pets everywhere 🐾', style: TextStyle(color: _textHint, fontSize: 11))),
                      const SizedBox(height: 20),
                    ]),
                  ),
                ),
              ],
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color color;
  const _StatCard({required this.value, required this.label, required this.icon, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
    decoration: BoxDecoration(color: color.withOpacity(0.09), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withOpacity(0.25))),
    child: Row(children: [
      Container(width: 36, height: 36, decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle), child: Icon(icon, color: color, size: 18)),
      const SizedBox(width: 10),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: _textSecondary, fontSize: 10)),
      ]),
    ]),
  );
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);
  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(), style: TextStyle(color: _textHint, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1));
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;
  const _SettingsTile({required this.icon, required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(12), border: Border.all(color: _border)),
    child: Row(children: [
      Container(width: 34, height: 34, decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 18)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(color: _textHint, fontSize: 10)),
        Text(value, style: TextStyle(color: _textPrimary, fontSize: 13, fontWeight: FontWeight.w500)),
      ])),
    ]),
  );
}