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

class PetsScreen extends StatefulWidget {
  const PetsScreen({super.key});
  @override
  State<PetsScreen> createState() => _PetsScreenState();
}

class _PetsScreenState extends State<PetsScreen> with TickerProviderStateMixin {
  List _pets = [];
  List _filtered = [];
  bool _loading = true;
  String _filter = 'all';
  final _searchCtrl = TextEditingController();
  late AnimationController _fadeCtrl;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _load();
    _searchCtrl.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService().getPets();
      if (res['success'] == true) {
        _pets = res['data'] ?? [];
        _applyFilter();
        _fadeCtrl.forward(from: 0);
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  void _applyFilter() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = _pets.where((p) {
        final matchSpecies = _filter == 'all' || p['species'] == _filter;
        final matchSearch = q.isEmpty ||
            (p['name'] ?? '').toLowerCase().contains(q) ||
            (p['breed'] ?? '').toLowerCase().contains(q);
        return matchSpecies && matchSearch;
      }).toList();
    });
  }

  Future<void> _deletePet(Map pet) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteConfirmDialog(pet: pet),
    );
    if (confirmed != true) return;
    try {
      final res = await ApiService().deletePet(pet['id']);
      if (res['success'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${pet['name']} has been removed'),
            backgroundColor: _riskCritical,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        _load();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text('Failed to delete pet'), backgroundColor: _riskCritical),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dogCount = _pets.where((p) => p['species'] == 'dog').length;
    final catCount = _pets.where((p) => p['species'] == 'cat').length;

    return Scaffold(
      backgroundColor: _bg,
      body: NestedScrollView(
        headerSliverBuilder: (ctx, _) => [
          SliverAppBar(
            expandedHeight: _pets.isEmpty ? 80 : 210,
            pinned: true,
            backgroundColor: _bg,
            title: Row(
              children: [
                const Text('🐾', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text('My Pets', style: TextStyle(color: _textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
              ],
            ),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [_primary, _primary.withOpacity(0.8)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
                  onPressed: () async { await context.push('/pets/add'); _load(); },
                ),
              ),
            ],
            flexibleSpace: _pets.isEmpty ? null : FlexibleSpaceBar(
              background: Padding(
                padding: const EdgeInsets.fromLTRB(16, 80, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _StatBadge(emoji: '🐶', label: 'Dogs', count: dogCount, color: _dogGold),
                        const SizedBox(width: 8),
                        _StatBadge(emoji: '🐱', label: 'Cats', count: catCount, color: _catPurple),
                        const SizedBox(width: 8),
                        _StatBadge(emoji: '❤️', label: 'Total', count: _pets.length, color: _primary),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _searchCtrl,
                      style: TextStyle(color: _textPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Search by name or breed...',
                        hintStyle: TextStyle(color: _textHint, fontSize: 13),
                        prefixIcon: Icon(Icons.search_rounded, color: _textHint, size: 20),
                        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        body: Column(
          children: [
            if (_pets.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    _FilterChip(label: '🐾 All', selected: _filter == 'all', onTap: () { setState(() => _filter = 'all'); _applyFilter(); }),
                    const SizedBox(width: 8),
                    _FilterChip(label: '🐶 Dogs', selected: _filter == 'dog', onTap: () { setState(() => _filter = 'dog'); _applyFilter(); }, color: _dogGold),
                    const SizedBox(width: 8),
                    _FilterChip(label: '🐱 Cats', selected: _filter == 'cat', onTap: () { setState(() => _filter = 'cat'); _applyFilter(); }, color: _catPurple),
                  ],
                ),
              ),
            ],
            Expanded(
              child: _loading
                  ? Center(child: CircularProgressIndicator(color: _primary))
                  : _pets.isEmpty
                      ? _EmptyState(onAdd: () async { await context.push('/pets/add'); _load(); })
                      : _filtered.isEmpty
                          ? _NoResultsState(onClear: () { _searchCtrl.clear(); setState(() => _filter = 'all'); _applyFilter(); })
                          : FadeTransition(
                              opacity: _fadeCtrl,
                              child: RefreshIndicator(
                                onRefresh: _load,
                                color: _primary,
                                child: ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                                  itemCount: _filtered.length,
                                  itemBuilder: (_, i) => _PetCard(
                                    pet: _filtered[i],
                                    onRefresh: _load,
                                    onDelete: () => _deletePet(_filtered[i]),
                                    index: i,
                                  ),
                                ),
                              ),
                            ),
            ),
          ],
        ),
      ),
      floatingActionButton: _pets.isEmpty ? null : FloatingActionButton.extended(
        onPressed: () async { await context.push('/pets/add'); _load(); },
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Pet', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String emoji, label;
  final int count;
  final Color color;
  const _StatBadge({required this.emoji, required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 14)),
              const SizedBox(width: 5),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$count', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(label, style: TextStyle(color: _textSecondary, fontSize: 10)),
                ],
              ),
            ],
          ),
        ),
      );
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;
  const _FilterChip({required this.label, required this.selected, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? _primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? c.withOpacity(0.18) : _surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? c : _border, width: selected ? 1.5 : 1),
        ),
        child: Text(label, style: TextStyle(color: selected ? c : _textSecondary, fontSize: 13, fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
      ),
    );
  }
}

class _PetCard extends StatelessWidget {
  final Map pet;
  final VoidCallback onRefresh;
  final VoidCallback onDelete;
  final int index;
  const _PetCard({required this.pet, required this.onRefresh, required this.onDelete, required this.index});

  @override
  Widget build(BuildContext context) {
    final iscat = pet['species'] == 'cat';
    final c = iscat ? _catPurple : _dogGold;
    final emoji = iscat ? '🐱' : '🐶';

    return GestureDetector(
      onTap: () => context.push('/pets/${pet['id']}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.withOpacity(0.3)),
          boxShadow: [BoxShadow(color: c.withOpacity(0.07), blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            // Top section with gradient
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [c.withOpacity(0.12), _card], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 68, height: 68,
                    decoration: BoxDecoration(
                      color: c.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: c.withOpacity(0.5), width: 2.5),
                      boxShadow: [BoxShadow(color: c.withOpacity(0.2), blurRadius: 10)],
                    ),
                    child: Center(child: Text(emoji, style: const TextStyle(fontSize: 32))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(pet['name'] ?? '', style: TextStyle(color: _textPrimary, fontWeight: FontWeight.bold, fontSize: 17))),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(color: c.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                              child: Text(iscat ? 'Cat' : 'Dog', style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        if (pet['breed'] != null) ...[
                          const SizedBox(height: 2),
                          Text(pet['breed'], style: TextStyle(color: _textSecondary, fontSize: 12)),
                        ],
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (pet['age_years'] != null)
                              _InfoPill(label: '${pet['age_years']} yrs', icon: Icons.cake_outlined, color: c),
                            if (pet['weight_kg'] != null)
                              _InfoPill(label: '${pet['weight_kg']} kg', icon: Icons.monitor_weight_outlined, color: c),
                            if (pet['gender'] != null && pet['gender'] != 'unknown')
                              _InfoPill(
                                label: pet['gender'] == 'male' ? '♂ Male' : '♀ Female',
                                icon: pet['gender'] == 'male' ? Icons.male_rounded : Icons.female_rounded,
                                color: c,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Divider
            Divider(height: 1, color: _border),
            // Action bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  _QuickAction(icon: Icons.monitor_heart_outlined, label: 'Health', color: _primary, onTap: () => context.push('/assess/${pet['id']}')),
                  const SizedBox(width: 6),
                  _QuickAction(icon: Icons.camera_alt_outlined, label: 'Scan', color: _secondary, onTap: () => context.push('/scan/${pet['id']}')),
                  const SizedBox(width: 6),
                  _QuickAction(icon: Icons.vaccines_outlined, label: 'Vaccine', color: _dogGold, onTap: () => context.push('/vaccination/${pet['id']}')),
                  const Spacer(),
                  // Delete
                  GestureDetector(
                    onTap: onDelete,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _riskCritical.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _riskCritical.withOpacity(0.3)),
                      ),
                      child: Icon(Icons.delete_outline_rounded, color: _riskCritical, size: 18),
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

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 4),
              Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
}

class _InfoPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _InfoPill({required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 11, color: color.withOpacity(0.7)),
            const SizedBox(width: 3),
            Text(label, style: TextStyle(color: _textSecondary, fontSize: 11)),
          ],
        ),
      );
}

class _DeleteConfirmDialog extends StatelessWidget {
  final Map pet;
  const _DeleteConfirmDialog({required this.pet});

  @override
  Widget build(BuildContext context) {
    final iscat = pet['species'] == 'cat';
    return AlertDialog(
      backgroundColor: _surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Text(iscat ? '🐱' : '🐶', style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 10),
          Expanded(child: Text('Remove ${pet['name']}?', style: TextStyle(color: _textPrimary, fontSize: 16))),
        ],
      ),
      content: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _riskCritical.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _riskCritical.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: _riskCritical, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'This will permanently delete ${pet['name']} along with all health records, assessments, and vaccinations. This cannot be undone.',
                style: TextStyle(color: _textSecondary, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('Cancel', style: TextStyle(color: _textSecondary)),
        ),
        ElevatedButton.icon(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(backgroundColor: _riskCritical, foregroundColor: Colors.white),
          icon: const Icon(Icons.delete_rounded, size: 16),
          label: const Text('Delete'),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120, height: 120,
              decoration: BoxDecoration(
                gradient: RadialGradient(colors: [_primary.withOpacity(0.15), Colors.transparent]),
                shape: BoxShape.circle,
              ),
              child: const Center(child: Text('🐾', style: TextStyle(fontSize: 56))),
            ),
            const SizedBox(height: 20),
            Text('No pets yet', style: TextStyle(color: _textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Add your first dog or cat to get started!', style: TextStyle(color: _textSecondary, fontSize: 14)),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add My First Pet'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14)),
            ),
          ],
        ),
      );
}

class _NoResultsState extends StatelessWidget {
  final VoidCallback onClear;
  const _NoResultsState({required this.onClear});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🔍', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            Text('No pets found', style: TextStyle(color: _textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Try a different search or filter', style: TextStyle(color: _textSecondary, fontSize: 13)),
            const SizedBox(height: 20),
            TextButton.icon(
              onPressed: onClear,
              icon: Icon(Icons.clear_all_rounded, color: _primary),
              label: Text('Clear filters', style: TextStyle(color: _primary)),
            ),
          ],
        ),
      );
}
