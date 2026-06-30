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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  String _name = '';
  List _pets = [];
  bool _loading = true;
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _load();
  }

  @override
  void dispose() { _pulseCtrl.dispose(); super.dispose(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _name = prefs.getString('user_name') ?? 'there';
    try {
      final res = await ApiService().getPets();
      if (res['success'] == true) _pets = res['data'] ?? [];
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final dogCount = _pets.where((p) => p['species'] == 'dog').length;
    final catCount = _pets.where((p) => p['species'] == 'cat').length;

    return Scaffold(
      backgroundColor: _bg,
      body: RefreshIndicator(
        onRefresh: _load,
        color: _primary,
        child: CustomScrollView(
          slivers: [
            // Hero Header
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_primary.withOpacity(0.2), _primary.withOpacity(0.05), _bg],
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${_greeting()},', style: TextStyle(color: _textSecondary, fontSize: 13)),
                            const SizedBox(height: 2),
                            Text('$_name 👋', style: TextStyle(color: _textPrimary, fontSize: 24, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const Spacer(),
                        AnimatedBuilder(
                          animation: _pulseCtrl,
                          builder: (_, __) => Container(
                            width: 50, height: 50,
                            decoration: BoxDecoration(
                              color: _primary.withOpacity(0.08 + _pulseCtrl.value * 0.08),
                              shape: BoxShape.circle,
                              border: Border.all(color: _primary.withOpacity(0.3 + _pulseCtrl.value * 0.2), width: 1.5),
                            ),
                            child: const Center(child: Text('🐾', style: TextStyle(fontSize: 22))),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Stats row
                    if (!_loading && _pets.isNotEmpty) Row(
                      children: [
                        _MiniStat(emoji: '🐶', label: 'Dogs', count: dogCount, color: _dogGold),
                        const SizedBox(width: 8),
                        _MiniStat(emoji: '🐱', label: 'Cats', count: catCount, color: _catPurple),
                        const SizedBox(width: 8),
                        _MiniStat(emoji: '❤️', label: 'Total', count: _pets.length, color: _primary),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([

                  // Emergency banner
                  _EmergencyBanner(),
                  const SizedBox(height: 20),

                  // Quick actions
                  Text('Quick Actions', style: TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                   childAspectRatio: 2.5,
                    children: [
                     _QuickCard(icon: '🩺', label: 'Health Triage', sub: 'Check symptoms', color: _primary, onTap: () {
  if (_pets.isEmpty) {
    context.push('/pets/add');
  } else if (_pets.length == 1) {
    context.push('/assess/${_pets[0]['id']}');
  } else {
    context.go('/pets');
  }
}),
                      _QuickCard(icon: '📷', label: 'AI Photo Scan', sub: 'Visual analysis', color: _secondary, onTap: () {
  if (_pets.isEmpty) {
    context.push('/pets/add');
  } else if (_pets.length == 1) {
    context.push('/scan/${_pets[0]['id']}');
  } else {
    context.go('/pets');
  }
}),
                      _QuickCard(icon: '🤖', label: 'AI Assistant', sub: 'Ask anything', color: _accent, onTap: () => context.go('/ai-chat')),
                      _QuickCard(icon: '💉', label: 'Vaccinations', sub: 'Track records', color: _dogGold, onTap: () => context.go('/pets')),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // My Pets section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('My Pets', style: TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
                      Row(children: [
                        GestureDetector(
                          onTap: () => context.push('/pets/add'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(color: _primary.withOpacity(0.12), borderRadius: BorderRadius.circular(8), border: Border.all(color: _primary.withOpacity(0.3))),
                            child: Row(children: [Icon(Icons.add, color: _primary, size: 14), const SizedBox(width: 3), Text('Add', style: TextStyle(color: _primary, fontSize: 12, fontWeight: FontWeight.bold))]),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(onPressed: () => context.go('/pets'), child: Text('See all', style: TextStyle(color: _textSecondary, fontSize: 12))),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_loading)
                    const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
                  else if (_pets.isEmpty)
                    _EmptyPetsCard(onTap: () => context.push('/pets/add'))
                  else
                    SizedBox(
                      height: 140,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _pets.length.clamp(0, 6),
                        itemBuilder: (_, i) => _PetChip(pet: _pets[i]),
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Tips section
                  _TipsCard(),
                  const SizedBox(height: 16),

                  // Dog/Cat only notice
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: _border)),
                    child: const Row(children: [
                      Text('🐶🐱', style: TextStyle(fontSize: 20)),
                      SizedBox(width: 12),
                      Expanded(child: Text('PawCare AI is optimized for dogs and cats only.', style: TextStyle(color: _textSecondary, fontSize: 13))),
                    ]),
                  ),
                  const SizedBox(height: 12),

                  // Disclaimer
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: _riskModerate.withOpacity(0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: _riskModerate.withOpacity(0.3))),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(Icons.info_outline, color: _riskModerate, size: 16),
                      const SizedBox(width: 10),
                      Expanded(child: Text('AI assessments are for educational guidance only — not a substitute for professional veterinary care.', style: TextStyle(color: _textSecondary, fontSize: 12))),
                    ]),
                  ),
                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String emoji, label;
  final int count;
  final Color color;
  const _MiniStat({required this.emoji, required this.label, required this.count, required this.color});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withOpacity(0.25))),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 5),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$count', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
          Text(label, style: TextStyle(color: _textSecondary, fontSize: 12)),
        ]),
      ]),
    ),
  );
}

class _EmergencyBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => context.go('/clinics'),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFB71C1C), Color(0xFFE53935)]),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: _riskCritical.withOpacity(0.35), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: const Row(children: [
        Text('🚨', style: TextStyle(fontSize: 26)),
        SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Pet Emergency?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          Text('Find the nearest 24hr vet clinic', style: TextStyle(color: Colors.white70, fontSize: 12)),
        ])),
        Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 14),
      ]),
    ),
  );
}

class _QuickCard extends StatelessWidget {
  final String icon, label, sub;
  final Color color;
  final VoidCallback onTap;
  const _QuickCard({required this.icon, required this.label, required this.sub, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(icon, style: const TextStyle(fontSize: 26)),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
        Text(sub, style: TextStyle(color: _textHint, fontSize: 10)),
      ]),
    ),
  );
}

class _PetChip extends StatelessWidget {
  final Map pet;
  const _PetChip({required this.pet});
  @override
  Widget build(BuildContext context) {
    final iscat = pet['species'] == 'cat';
    final c = iscat ? _catPurple : _dogGold;
    return GestureDetector(
      onTap: () => context.push('/pets/${pet['id']}'),
      child: Container(
        width: 110,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.withOpacity(0.35)),
          boxShadow: [BoxShadow(color: c.withOpacity(0.08), blurRadius: 8)],
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: c.withOpacity(0.15), shape: BoxShape.circle, border: Border.all(color: c.withOpacity(0.4), width: 2)),
            child: Center(child: Text(iscat ? '🐱' : '🐶', style: const TextStyle(fontSize: 26))),
          ),
          const SizedBox(height: 8),
          Text(pet['name'], style: TextStyle(color: _textPrimary, fontWeight: FontWeight.bold, fontSize: 13), overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
            child: Text(iscat ? 'Cat' : 'Dog', style: TextStyle(color: c, fontSize: 10, fontWeight: FontWeight.w600)),
          ),
        ]),
      ),
    );
  }
}

class _EmptyPetsCard extends StatelessWidget {
  final VoidCallback onTap;
  const _EmptyPetsCard({required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 110,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border, style: BorderStyle.solid),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.add_circle_outline_rounded, color: _primary, size: 32),
        const SizedBox(height: 8),
        Text('Add your first pet', style: TextStyle(color: _primary, fontWeight: FontWeight.w600, fontSize: 14)),
        Text('Tap here to get started', style: TextStyle(color: _textHint, fontSize: 12)),
      ]),
    ),
  );
}

class _TipsCard extends StatelessWidget {
  static const _tips = [
    ('🐾', 'Regular check-ups', 'Schedule vet visits every 6–12 months even when your pet seems healthy.'),
    ('💧', 'Stay hydrated', 'Always ensure fresh water is available. Dehydration is a silent health risk.'),
    ('🥗', 'Balanced diet', 'Avoid feeding table scraps. Stick to vet-approved food for your pet\'s breed & age.'),
    ('🏃', 'Daily exercise', 'Dogs need 30–60 min of activity daily. Even indoor cats benefit from play.'),
  ];

  @override
  Widget build(BuildContext context) {
    final tip = _tips[DateTime.now().day % _tips.length];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [_accent.withOpacity(0.12), _accent.withOpacity(0.05)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _accent.withOpacity(0.3)),
      ),
      child: Row(children: [
        Text(tip.$1, style: const TextStyle(fontSize: 28)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: _accent.withOpacity(0.2), borderRadius: BorderRadius.circular(6)),
              child: Text('💡 Daily Tip', style: TextStyle(color: _accent, fontSize: 9, fontWeight: FontWeight.bold)),
            ),
          ]),
          const SizedBox(height: 4),
          Text(tip.$2, style: TextStyle(color: _textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 2),
          Text(tip.$3, style: TextStyle(color: _textSecondary, fontSize: 11, height: 1.4)),
        ])),
      ]),
    );
  }
}
