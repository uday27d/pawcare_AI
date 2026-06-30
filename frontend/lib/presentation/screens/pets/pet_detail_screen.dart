import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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

class PetDetailScreen extends StatefulWidget {
  final int petId;
  const PetDetailScreen({super.key, required this.petId});
  @override
  State<PetDetailScreen> createState() => _PetDetailScreenState();
}

class _PetDetailScreenState extends State<PetDetailScreen> {
  Map? _pet;
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final res = await ApiService().getPet(widget.petId);
      if (res['success'] == true) setState(() { _pet = res['data']; _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  Future<void> _deletePet() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(children: [
          Text(_pet!['species'] == 'cat' ? '🐱' : '🐶', style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 10),
          Expanded(child: Text('Remove ${_pet!['name']}?', style: TextStyle(color: _textPrimary, fontSize: 16))),
        ]),
        content: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: _riskCritical.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: _riskCritical.withOpacity(0.3))),
          child: Row(children: [
            Icon(Icons.warning_amber_rounded, color: _riskCritical, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text('This will permanently delete ${_pet!['name']} and all health records. This cannot be undone.', style: TextStyle(color: _textSecondary, fontSize: 12))),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancel', style: TextStyle(color: _textSecondary))),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: _riskCritical, foregroundColor: Colors.white),
            icon: const Icon(Icons.delete_rounded, size: 16),
            label: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final res = await ApiService().deletePet(widget.petId);
      if (res['success'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('${_pet!['name']} has been removed'),
          backgroundColor: _riskCritical,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
        context.go('/pets');
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('Failed to delete. Please try again.'), backgroundColor: _riskCritical),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return Scaffold(backgroundColor: _bg, body: Center(child: CircularProgressIndicator(color: _primary)));
    if (_pet == null) return Scaffold(backgroundColor: _bg, appBar: AppBar(), body: Center(child: Text('Pet not found', style: TextStyle(color: _textPrimary))));

    final iscat = _pet!['species'] == 'cat';
    final c = iscat ? _catPurple : _dogGold;
    final emoji = iscat ? '🐱' : '🐶';
    final assessments = List.from(_pet!['recent_assessments'] ?? []);
    final vaccinations = List.from(_pet!['vaccinations'] ?? []);

    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: _bg,
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: _riskCritical.withOpacity(0.15), borderRadius: BorderRadius.circular(10), border: Border.all(color: _riskCritical.withOpacity(0.4))),
                  child: Icon(Icons.delete_outline_rounded, color: _riskCritical, size: 18),
                ),
                onPressed: _deletePet,
                tooltip: 'Delete Pet',
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [c.withOpacity(0.3), c.withOpacity(0.08), _bg], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 90, height: 90,
                        decoration: BoxDecoration(
                          color: c.withOpacity(0.18),
                          shape: BoxShape.circle,
                          border: Border.all(color: c.withOpacity(0.6), width: 3),
                          boxShadow: [BoxShadow(color: c.withOpacity(0.3), blurRadius: 20)],
                        ),
                        child: Center(child: Text(emoji, style: const TextStyle(fontSize: 44))),
                      ),
                      const SizedBox(height: 10),
                      Text(_pet!['name'], style: TextStyle(color: _textPrimary, fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 3),
                      Text(
                        '${iscat ? 'Cat' : 'Dog'}${_pet!['breed'] != null ? ' · ${_pet!['breed']}' : ''}',
                        style: TextStyle(color: _textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_pet!['age_years'] != null) _HeaderPill('${_pet!['age_years']} yrs', Icons.cake_outlined, c),
                          if (_pet!['weight_kg'] != null) ...[const SizedBox(width: 8), _HeaderPill('${_pet!['weight_kg']} kg', Icons.monitor_weight_outlined, c)],
                          if (_pet!['gender'] != null && _pet!['gender'] != 'unknown') ...[
                            const SizedBox(width: 8),
                            _HeaderPill(_pet!['gender'] == 'male' ? '♂ Male' : '♀ Female', _pet!['gender'] == 'male' ? Icons.male_rounded : Icons.female_rounded, c),
                          ],
                        ],
                      ),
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
                // Quick actions
                Row(
                  children: [
                    _ActionBtn(label: '🩺 Health Check', color: _primary, onTap: () => context.push('/assess/${widget.petId}')),
                    const SizedBox(width: 10),
                    _ActionBtn(label: '📷 AI Scan', color: _secondary, onTap: () => context.push('/scan/${widget.petId}')),
                    const SizedBox(width: 10),
                    _ActionBtn(label: '💉 Vaccine', color: _dogGold, onTap: () => context.push('/vaccination/${widget.petId}')),
                  ],
                ),
                const SizedBox(height: 20),

                // Pet Info Card
                _SectionTitle('🐾 Pet Info', c),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.withOpacity(0.2))),
                  child: Column(
                    children: [
                      _InfoRow('Age', _pet!['age_years'] != null ? '${_pet!['age_years']} years' : 'Unknown'),
                      Divider(color: _border, height: 16),
                      _InfoRow('Weight', _pet!['weight_kg'] != null ? '${_pet!['weight_kg']} kg' : 'Unknown'),
                      Divider(color: _border, height: 16),
                      _InfoRow('Gender', (_pet!['gender'] ?? 'Unknown').toString().capitalize()),
                      Divider(color: _border, height: 16),
                      _InfoRow('Color / Coat', _pet!['color'] ?? 'Not specified'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Health Summary
                Row(
                  children: [
                    Expanded(child: _StatCard(value: assessments.length.toString(), label: 'Health Checks', color: _primary, icon: Icons.monitor_heart_outlined)),
                    const SizedBox(width: 10),
                    Expanded(child: _StatCard(value: vaccinations.length.toString(), label: 'Vaccinations', color: _dogGold, icon: Icons.vaccines_outlined)),
                    const SizedBox(width: 10),
                    Expanded(child: _StatCard(
                      value: assessments.isEmpty ? '—' : (assessments.first['risk_level'] ?? 'low').toString().toUpperCase().substring(0, 3),
                      label: 'Last Risk',
                      color: assessments.isEmpty ? _textHint : riskColor(assessments.first['risk_level'] ?? 'low'),
                      icon: Icons.health_and_safety_outlined,
                    )),
                  ],
                ),
                const SizedBox(height: 20),

                // Recent Health Checks
                _SectionTitle('🩺 Recent Health Checks', _primary),
                const SizedBox(height: 8),
                if (assessments.isEmpty)
                  _EmptySection(label: 'No health checks yet', hint: 'Tap "Health Check" above to start')
                else
                  ...assessments.map((a) => _AssessmentItem(a: a)),
                const SizedBox(height: 20),

                // Vaccinations
                _SectionTitle('💉 Vaccinations', _dogGold),
                const SizedBox(height: 8),
                if (vaccinations.isEmpty)
                  _EmptySection(label: 'No vaccinations recorded', hint: 'Tap "Vaccine" above to add one')
                else
                  ...vaccinations.take(5).map((v) => _VaccineItem(v: v)),

                const SizedBox(height: 24),

                // Delete Pet Button
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _riskCritical.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _riskCritical.withOpacity(0.3)),
                  ),
                  child: TextButton.icon(
                    onPressed: _deletePet,
                    icon: Icon(Icons.delete_outline_rounded, color: _riskCritical, size: 18),
                    label: Text('Remove ${_pet!['name']} from my pets', style: TextStyle(color: _riskCritical, fontSize: 13)),
                  ),
                ),
                const SizedBox(height: 30),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _HeaderPill(this.label, this.icon, this.color);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.3))),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 12, color: color),
      const SizedBox(width: 4),
      Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    ]),
  );
}

class _StatCard extends StatelessWidget {
  final String value, label;
  final Color color;
  final IconData icon;
  const _StatCard({required this.value, required this.label, required this.color, required this.icon});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
    decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity(0.25))),
    child: Column(children: [
      Icon(icon, color: color, size: 20),
      const SizedBox(height: 6),
      Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 2),
      Text(label, style: TextStyle(color: _textSecondary, fontSize: 10), textAlign: TextAlign.center),
    ]),
  );
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({required this.label, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity(0.35))),
        child: Center(child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700), textAlign: TextAlign.center)),
      ),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  final String text;
  final Color color;
  const _SectionTitle(this.text, this.color);
  @override
  Widget build(BuildContext context) => Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 15));
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow(this.label, this.value);
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: TextStyle(color: _textSecondary, fontSize: 13)),
      Text(value, style: TextStyle(color: _textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
    ],
  );
}

class _AssessmentItem extends StatelessWidget {
  final Map a;
  const _AssessmentItem({required this.a});
  @override
  Widget build(BuildContext context) {
    final c = riskColor(a['risk_level'] ?? 'low');
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.withOpacity(0.3))),
      child: Row(children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: c.withOpacity(0.15), shape: BoxShape.circle), child: Icon(riskIcon(a['risk_level'] ?? 'low'), color: c, size: 18)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Risk: ${(a['risk_level'] ?? 'low').toUpperCase()}', style: TextStyle(color: c, fontWeight: FontWeight.bold, fontSize: 13)),
          Text('Score: ${a['risk_score'] ?? 0}', style: TextStyle(color: _textSecondary, fontSize: 11)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Text('${a['risk_score'] ?? 0} pts', style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.bold)),
        ),
      ]),
    );
  }
}

class _VaccineItem extends StatelessWidget {
  final Map v;
  const _VaccineItem({required this.v});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(12), border: Border.all(color: _dogGold.withOpacity(0.25))),
    child: Row(children: [
      Container(width: 36, height: 36, decoration: BoxDecoration(color: _dogGold.withOpacity(0.15), shape: BoxShape.circle), child: const Center(child: Text('💉', style: TextStyle(fontSize: 18)))),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(v['vaccine_name'] ?? '', style: TextStyle(color: _textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
        Text('Given: ${v['given_date'] ?? 'Unknown'}', style: TextStyle(color: _textSecondary, fontSize: 11)),
      ])),
      if (v['next_due_date'] != null)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: _dogGold.withOpacity(0.15), borderRadius: BorderRadius.circular(8), border: Border.all(color: _dogGold.withOpacity(0.3))),
          child: Column(children: [
            Text('Due', style: TextStyle(color: _dogGold, fontSize: 9)),
            Text(v['next_due_date'], style: TextStyle(color: _dogGold, fontSize: 10, fontWeight: FontWeight.bold)),
          ]),
        ),
    ]),
  );
}

class _EmptySection extends StatelessWidget {
  final String label, hint;
  const _EmptySection({required this.label, required this.hint});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: _border)),
    child: Column(children: [
      Text(label, style: TextStyle(color: _textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
      const SizedBox(height: 2),
      Text(hint, style: TextStyle(color: _textHint, fontSize: 11)),
    ]),
  );
}

extension StringExtension on String {
  String capitalize() => isEmpty ? '' : '${this[0].toUpperCase()}${substring(1)}';
}
