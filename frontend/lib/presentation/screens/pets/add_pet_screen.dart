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

class AddPetScreen extends StatefulWidget {
  const AddPetScreen({super.key});
  @override
  State<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends State<AddPetScreen> with SingleTickerProviderStateMixin {
  String _species = 'dog';
  final _nameCtrl = TextEditingController();
  final _breedCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _colorCtrl = TextEditingController();
  String _gender = 'unknown';
  String? _selectedBreed;
  bool _loading = false;
  String? _error;
  late AnimationController _animCtrl;

  static const _dogBreeds = ['Labrador', 'German Shepherd', 'Golden Retriever', 'Poodle', 'Beagle', 'Bulldog', 'Rottweiler', 'Doberman', 'Husky', 'Indie (Street Dog)', 'Other'];
  static const _catBreeds = ['Persian', 'Siamese', 'Maine Coon', 'Ragdoll', 'Bengal', 'British Shorthair', 'Stray/Indie Cat', 'Other'];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _animCtrl.forward();
  }

  @override
  void dispose() { _animCtrl.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) { setState(() => _error = 'Pet name is required'); return; }
    setState(() { _loading = true; _error = null; });
    try {
      final breed = _selectedBreed == 'Other' ? _breedCtrl.text.trim() : _selectedBreed;
      final res = await ApiService().addPet({
        'name': _nameCtrl.text.trim(),
        'species': _species,
        'breed': (breed?.isEmpty ?? true) ? null : breed,
        'age_years': _ageCtrl.text.isEmpty ? null : double.tryParse(_ageCtrl.text),
        'weight_kg': _weightCtrl.text.isEmpty ? null : double.tryParse(_weightCtrl.text),
        'gender': _gender,
        'color': _colorCtrl.text.trim().isEmpty ? null : _colorCtrl.text.trim(),
      });
      if (res['success'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('${_nameCtrl.text} added successfully! 🐾'),
          backgroundColor: _riskLow,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
        context.pop();
      } else {
        setState(() => _error = res['message'] ?? 'Failed to add pet');
      }
    } catch (e) {
      setState(() => _error = 'Connection error. Is the server running?');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _species == 'cat' ? _catPurple : _dogGold;
    final breeds = _species == 'dog' ? _dogBreeds : _catBreeds;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: Text('Add ${_species == 'dog' ? 'Dog' : 'Cat'} 🐾'),
        backgroundColor: _bg,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: FadeTransition(
          opacity: _animCtrl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Species selector ────────────────────────────────
              _SectionLabel('Choose Species'),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _SpeciesCard(emoji: '🐶', label: 'Dog', selected: _species == 'dog', color: _dogGold, onTap: () => setState(() { _species = 'dog'; _selectedBreed = null; }))),
                const SizedBox(width: 12),
                Expanded(child: _SpeciesCard(emoji: '🐱', label: 'Cat', selected: _species == 'cat', color: _catPurple, onTap: () => setState(() { _species = 'cat'; _selectedBreed = null; }))),
              ]),
              const SizedBox(height: 22),

              // ── Error ───────────────────────────────────────────
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: _riskCritical.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: _riskCritical.withOpacity(0.4))),
                  child: Row(children: [
                    Icon(Icons.error_outline, color: _riskCritical, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_error!, style: TextStyle(color: _riskCritical, fontSize: 13))),
                  ]),
                ),
                const SizedBox(height: 14),
              ],

              // ── Basic Info ──────────────────────────────────────
              _SectionLabel('Basic Info'),
              const SizedBox(height: 10),

              TextField(
                controller: _nameCtrl,
                style: TextStyle(color: _textPrimary),
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: '${_species == 'dog' ? '🐶' : '🐱'} Pet Name *',
                  hintText: _species == 'dog' ? 'e.g. Buddy, Bruno, Max' : 'e.g. Whiskers, Luna, Bella',
                  hintStyle: TextStyle(color: _textHint, fontSize: 12),
                  prefixIcon: Icon(Icons.pets_rounded, color: c, size: 20),
                ),
              ),
              const SizedBox(height: 14),

              DropdownButtonFormField<String>(
                value: _selectedBreed,
                dropdownColor: _surface,
                style: TextStyle(color: _textPrimary),
                decoration: InputDecoration(
                  labelText: 'Breed',
                  prefixIcon: Icon(Icons.category_outlined, color: _textHint, size: 20),
                ),
                items: breeds.map((b) => DropdownMenuItem(value: b, child: Text(b, style: TextStyle(color: _textPrimary)))).toList(),
                onChanged: (v) => setState(() { _selectedBreed = v; if (v != 'Other') _breedCtrl.clear(); }),
              ),
              if (_selectedBreed == 'Other') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _breedCtrl,
                  style: TextStyle(color: _textPrimary),
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: 'Enter breed name', prefixIcon: Icon(Icons.edit_outlined, color: _textHint, size: 20)),
                ),
              ],
              const SizedBox(height: 14),

              // Age + Weight
              Row(children: [
                Expanded(child: TextField(
                  controller: _ageCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: TextStyle(color: _textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Age (years)',
                    hintText: 'e.g. 2.5',
                    prefixIcon: Icon(Icons.cake_outlined, color: _textHint, size: 20),
                  ),
                )),
                const SizedBox(width: 12),
                Expanded(child: TextField(
                  controller: _weightCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: TextStyle(color: _textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Weight (kg)',
                    hintText: 'e.g. 8.5',
                    prefixIcon: Icon(Icons.monitor_weight_outlined, color: _textHint, size: 20),
                  ),
                )),
              ]),
              const SizedBox(height: 14),

              TextField(
                controller: _colorCtrl,
                style: TextStyle(color: _textPrimary),
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Color / Coat description',
                  hintText: 'e.g. Golden with white patches',
                  hintStyle: TextStyle(color: _textHint, fontSize: 12),
                  prefixIcon: Icon(Icons.color_lens_outlined, color: _textHint, size: 20),
                ),
              ),
              const SizedBox(height: 20),

              // ── Gender ──────────────────────────────────────────
              _SectionLabel('Gender'),
              const SizedBox(height: 10),
              Row(children: ['male', 'female', 'unknown'].asMap().entries.map((e) {
                final g = e.value;
                final sel = _gender == g;
                final isLast = e.key == 2;
                final icon = g == 'male' ? '♂' : g == 'female' ? '♀' : '?';
                return Expanded(child: GestureDetector(
                  onTap: () => setState(() => _gender = g),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: EdgeInsets.only(right: isLast ? 0 : 8),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: sel ? c.withOpacity(0.15) : _surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: sel ? c : _border, width: sel ? 1.5 : 1),
                    ),
                    child: Column(children: [
                      Text(icon, style: TextStyle(color: sel ? c : _textHint, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 3),
                      Text(g[0].toUpperCase() + g.substring(1), style: TextStyle(color: sel ? c : _textSecondary, fontSize: 12, fontWeight: sel ? FontWeight.bold : FontWeight.normal)),
                    ]),
                  ),
                ));
              }).toList()),
              const SizedBox(height: 28),

              // ── Preview card ─────────────────────────────────────
              if (_nameCtrl.text.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: c.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c.withOpacity(0.3)),
                  ),
                  child: Row(children: [
                    Container(width: 52, height: 52, decoration: BoxDecoration(color: c.withOpacity(0.15), shape: BoxShape.circle, border: Border.all(color: c.withOpacity(0.4), width: 2)), child: Center(child: Text(_species == 'cat' ? '🐱' : '🐶', style: const TextStyle(fontSize: 26)))),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Preview', style: TextStyle(color: _textHint, fontSize: 10, fontWeight: FontWeight.w500)),
                      Text(_nameCtrl.text, style: TextStyle(color: _textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('${_species == 'dog' ? 'Dog' : 'Cat'}${(_selectedBreed != null && _selectedBreed != 'Other') ? ' · $_selectedBreed' : ''}', style: TextStyle(color: _textSecondary, fontSize: 12)),
                    ])),
                  ]),
                ),
                const SizedBox(height: 16),
              ],

              // ── Save button ──────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _loading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text(_species == 'dog' ? '🐶' : '🐱', style: const TextStyle(fontSize: 18)),
                          const SizedBox(width: 8),
                          Text('Add ${_species == 'dog' ? 'Dog' : 'Cat'}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ]),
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

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(text, style: TextStyle(color: _textSecondary, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5));
}

class _SpeciesCard extends StatelessWidget {
  final String emoji, label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const _SpeciesCard({required this.emoji, required this.label, required this.selected, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(vertical: 22),
      decoration: BoxDecoration(
        color: selected ? color.withOpacity(0.15) : _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: selected ? color : _border, width: selected ? 2 : 1),
        boxShadow: selected ? [BoxShadow(color: color.withOpacity(0.2), blurRadius: 14)] : null,
      ),
      child: Column(children: [
        Text(emoji, style: const TextStyle(fontSize: 40)),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(color: selected ? color : _textSecondary, fontWeight: FontWeight.bold, fontSize: 15)),
        if (selected) ...[
          const SizedBox(height: 4),
          Container(width: 20, height: 3, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        ],
      ]),
    ),
  );
}
