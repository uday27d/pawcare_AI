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

class SymptomScreen extends StatefulWidget {
  final int petId;
  const SymptomScreen({super.key, required this.petId});
  @override
  State<SymptomScreen> createState() => _SymptomScreenState();
}

class _SymptomScreenState extends State<SymptomScreen> {
  final Set<String> _selected = {};
  bool _loading = false;
  Map? _pet;

  static const _categories = {
    '🚨 Critical / Emergency': ['difficulty_breathing', 'unconsciousness', 'uncontrolled_bleeding', 'collapse', 'seizures', 'suspected_poisoning', 'blue_gums', 'choking'],
    '⚠️ High Severity': ['pale_gums', 'severe_pain', 'unable_to_stand', 'trauma_hit_by_vehicle', 'suspected_fracture', 'heatstroke', 'severe_vomiting', 'severe_diarrhea', 'eye_injury', 'rapid_weak_pulse'],
    '🔶 Moderate': ['not_eating', 'limping', 'persistent_cough', 'fever', 'swelling', 'excessive_thirst', 'frequent_urination', 'hair_loss', 'skin_irritation', 'ear_discharge'],
    '🟢 Mild': ['lethargy', 'minor_cut', 'sneezing', 'mild_vomiting', 'mild_diarrhea', 'reduced_appetite', 'itching'],
  };

  @override
  void initState() { super.initState(); _loadPet(); }

  Future<void> _loadPet() async {
    try {
      final res = await ApiService().getPet(widget.petId);
      if (res['success'] == true) setState(() => _pet = res['data']);
    } catch (_) {}
  }

  String _label(String sym) => sym.replaceAll('_', ' ').split(' ').map((w) => w[0].toUpperCase() + w.substring(1)).join(' ');

  Future<void> _submit() async {
    if (_selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Please select at least one symptom'), backgroundColor: _riskModerate, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await ApiService().createAssessment({'pet_id': widget.petId, 'symptoms': _selected.toList()});
      if (res['success'] == true && mounted) context.push('/result', extra: res['data'] as Map<String, dynamic>);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Connection error'), backgroundColor: _riskCritical));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Color _categoryColor(String key) {
    if (key.contains('Critical')) return _riskCritical;
    if (key.contains('High')) return _riskHigh;
    if (key.contains('Moderate')) return _riskModerate;
    return _riskLow;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: Text(_pet != null ? '${_pet!['name']}\'s Health Check' : 'Health Check'),
        actions: [
          if (_selected.isNotEmpty)
            GestureDetector(
              onTap: () => setState(() => _selected.clear()),
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: _riskCritical.withOpacity(0.12), borderRadius: BorderRadius.circular(10), border: Border.all(color: _riskCritical.withOpacity(0.3))),
                child: Text('Clear (${_selected.length})', style: TextStyle(color: _riskCritical, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar
          if (_selected.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: _surface,
              child: Row(children: [
                Icon(Icons.monitor_heart_outlined, color: _primary, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text('${_selected.length} symptom${_selected.length > 1 ? 's' : ''} selected', style: TextStyle(color: _textPrimary, fontSize: 13, fontWeight: FontWeight.w600))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: _primary.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                  child: Text('${_selected.length}', style: TextStyle(color: _primary, fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ]),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: _border)),
                  child: Row(children: [
                    Icon(Icons.info_outline, color: _textHint, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Select all symptoms you currently observe in your pet.', style: TextStyle(color: _textSecondary, fontSize: 13))),
                  ]),
                ),
                const SizedBox(height: 16),
                ..._categories.entries.map((entry) {
                  final catColor = _categoryColor(entry.key);
                  final selectedInCat = entry.value.where((s) => _selected.contains(s)).length;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: catColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10), border: Border.all(color: catColor.withOpacity(0.3))),
                        child: Row(children: [
                          Text(entry.key, style: TextStyle(color: catColor, fontWeight: FontWeight.bold, fontSize: 13)),
                          const Spacer(),
                          if (selectedInCat > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: catColor.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                              child: Text('$selectedInCat selected', style: TextStyle(color: catColor, fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                        ]),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8, runSpacing: 8,
                        children: entry.value.map((sym) {
                          final sel = _selected.contains(sym);
                          return FilterChip(
                            label: Text(_label(sym), style: TextStyle(color: sel ? Colors.white : _textSecondary, fontSize: 12, fontWeight: sel ? FontWeight.w600 : FontWeight.normal)),
                            selected: sel,
                            onSelected: (v) => setState(() => v ? _selected.add(sym) : _selected.remove(sym)),
                            selectedColor: catColor,
                            backgroundColor: _surface,
                            side: BorderSide(color: sel ? catColor : _border),
                            checkmarkColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                }).toList(),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: _surface, border: Border(top: BorderSide(color: _border))),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: _loading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Icon(Icons.monitor_heart_rounded, size: 18),
                        const SizedBox(width: 8),
                        Text('Analyse ${_selected.length} Symptom${_selected.length != 1 ? 's' : ''} 🩺', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      ]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
