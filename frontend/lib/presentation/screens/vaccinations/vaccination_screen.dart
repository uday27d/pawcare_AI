import 'package:flutter/material.dart';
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

class VaccinationScreen extends StatefulWidget {
  final int petId;
  const VaccinationScreen({super.key, required this.petId});
  @override
  State<VaccinationScreen> createState() => _VaccinationScreenState();
}

class _VaccinationScreenState extends State<VaccinationScreen> with SingleTickerProviderStateMixin {
  Map? _pet;
  bool _loading = true;
  bool _saving = false;
  late TabController _tabCtrl;

  final _vaccineCtrl = TextEditingController();
  final _vetCtrl = TextEditingController();
  final _clinicCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime? _givenDate;
  DateTime? _nextDate;
  String? _selectedVaccine;

  static const _dogVaccines = ['Rabies', 'DHPPiL (5-in-1)', 'Bordetella', 'Leptospirosis', 'Canine Influenza', 'Other'];
  static const _catVaccines = ['Rabies', 'Feline FVRCP', 'FeLV (Cat Leukemia)', 'Bordetella', 'Other'];

  static const _schedule = [
    ('6–8 weeks', 'DHPPiL (5-in-1) 1st dose'),
    ('1 month later', 'DHPPiL booster'),
    ('3 months', 'Rabies + DHPPiL booster'),
    ('6 months', 'Strengthening immunity boosters'),
    ('Yearly', 'Annual boosters + Rabies renewal'),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _loadPet();
  }

  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  Future<void> _loadPet() async {
    try {
      final res = await ApiService().getPet(widget.petId);
      if (res['success'] == true) setState(() { _pet = res['data']; _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  Future<void> _pickDate(bool isGiven) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2010),
      lastDate: DateTime(2035),
     builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: ColorScheme.light(
            primary: _primary,
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: Colors.black,
          ),
        ),
        child: child!,
      ),  
    );
    if (picked != null) setState(() => isGiven ? _givenDate = picked : _nextDate = picked);
  }

  Future<void> _save() async {
    final vaccName = _selectedVaccine == 'Other' ? _vaccineCtrl.text.trim() : _selectedVaccine;
    if (vaccName == null || vaccName.isEmpty || _givenDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Vaccine name and given date are required'), backgroundColor: _riskModerate, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
      return;
    }
    setState(() => _saving = true);
    try {
      final res = await ApiService().addVaccination({
        'pet_id': widget.petId,
        'vaccine_name': vaccName,
        'given_date': _givenDate!.toIso8601String().split('T')[0],
        'next_due_date': _nextDate?.toIso8601String().split('T')[0],
        'vet_name': _vetCtrl.text.trim().isEmpty ? null : _vetCtrl.text.trim(),
        'clinic_name': _clinicCtrl.text.trim().isEmpty ? null : _clinicCtrl.text.trim(),
        'notes': _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      });
      if (res['success'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('✅ Vaccination recorded for ${_pet?['name'] ?? 'pet'}!'),
          backgroundColor: _riskLow,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Connection error'), backgroundColor: _riskCritical));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final iscat = _pet?['species'] == 'cat';
    final vaccines = iscat ? _catVaccines : _dogVaccines;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: Text(_pet != null ? '💉 ${_pet!['name']}\'s Vaccines' : 'Add Vaccination'),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: _dogGold,
          labelColor: _dogGold,
          unselectedLabelColor: _textHint,
          tabs: const [Tab(text: 'Add Record'), Tab(text: 'Schedule')],
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: _primary))
          : TabBarView(
              controller: _tabCtrl,
              children: [
                // ── TAB 1: Add Record ──────────────────────────────
                SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Pet info chip
                      if (_pet != null) Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: _dogGold.withOpacity(0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: _dogGold.withOpacity(0.25))),
                        child: Row(children: [
                          Text(iscat ? '🐱' : '🐶', style: const TextStyle(fontSize: 22)),
                          const SizedBox(width: 10),
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(_pet!['name'], style: TextStyle(color: _textPrimary, fontWeight: FontWeight.bold)),
                            Text('${iscat ? 'Cat' : 'Dog'}${_pet!['breed'] != null ? ' · ${_pet!['breed']}' : ''}', style: TextStyle(color: _textSecondary, fontSize: 12)),
                          ]),
                        ]),
                      ),
                      const SizedBox(height: 20),

                      Text('Vaccine Details', style: TextStyle(color: _textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 12),

                      DropdownButtonFormField<String>(
                        value: _selectedVaccine,
                        dropdownColor: _surface,
                        style: TextStyle(color: _textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Vaccine Name *',
                          prefixIcon: Icon(Icons.vaccines_outlined, color: _textHint, size: 20),
                        ),
                        items: vaccines.map((v) => DropdownMenuItem(value: v, child: Text(v, style: TextStyle(color: _textPrimary)))).toList(),
                        onChanged: (v) => setState(() { _selectedVaccine = v; if (v != 'Other') _vaccineCtrl.clear(); }),
                      ),
                      if (_selectedVaccine == 'Other') ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _vaccineCtrl,
                          style: TextStyle(color: _textPrimary),
                          decoration: InputDecoration(labelText: 'Vaccine name', prefixIcon: Icon(Icons.edit_outlined, color: _textHint, size: 20)),
                        ),
                      ],
                      const SizedBox(height: 14),

                      Row(children: [
                        Expanded(child: _DateField(label: 'Date Given *', date: _givenDate, onTap: () => _pickDate(true))),
                        const SizedBox(width: 12),
                        Expanded(child: _DateField(label: 'Next Due Date', date: _nextDate, onTap: () => _pickDate(false))),
                      ]),
                      const SizedBox(height: 14),

                      Text('Vet Details (Optional)', style: TextStyle(color: _textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 10),

                      TextField(
                        controller: _vetCtrl,
                        style: TextStyle(color: _textPrimary),
                        decoration: InputDecoration(labelText: 'Vet Name', prefixIcon: Icon(Icons.person_outline, color: _textHint, size: 20)),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _clinicCtrl,
                        style: TextStyle(color: _textPrimary),
                        decoration: InputDecoration(labelText: 'Clinic Name', prefixIcon: Icon(Icons.local_hospital_outlined, color: _textHint, size: 20)),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _notesCtrl,
                        style: TextStyle(color: _textPrimary),
                        maxLines: 2,
                        decoration: InputDecoration(labelText: 'Notes (reactions, batch no...)', prefixIcon: Icon(Icons.notes_outlined, color: _textHint, size: 20)),
                      ),
                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _saving ? null : _save,
                          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                          child: _saving
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text('💉 Save Vaccination Record', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── TAB 2: Schedule ──────────────────────────────
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: _dogGold.withOpacity(0.1), borderRadius: BorderRadius.circular(14), border: Border.all(color: _dogGold.withOpacity(0.3))),
                        child: Row(children: [
                          const Text('💉', style: TextStyle(fontSize: 24)),
                          const SizedBox(width: 12),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Recommended Vaccination Schedule', style: TextStyle(color: _dogGold, fontWeight: FontWeight.bold, fontSize: 14)),
                            Text('For dogs and cats (India)', style: TextStyle(color: _textSecondary, fontSize: 11)),
                          ])),
                        ]),
                      ),
                      const SizedBox(height: 16),
                      ..._schedule.asMap().entries.map((e) => _ScheduleItem(step: e.key + 1, timing: e.value.$1, vaccine: e.value.$2)),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: _accent.withOpacity(0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: _accent.withOpacity(0.25))),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Icon(Icons.tips_and_updates_outlined, color: _accent, size: 16),
                          const SizedBox(width: 8),
                          Expanded(child: Text('Always consult your vet to customize the schedule based on your pet\'s age, health status, and regional disease prevalence.', style: TextStyle(color: _textSecondary, fontSize: 12, height: 1.5))),
                        ]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _ScheduleItem extends StatelessWidget {
  final int step;
  final String timing, vaccine;
  const _ScheduleItem({required this.step, required this.timing, required this.vaccine});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)),
    child: Row(children: [
      Container(
        width: 32, height: 32,
        decoration: BoxDecoration(color: _dogGold.withOpacity(0.15), shape: BoxShape.circle, border: Border.all(color: _dogGold.withOpacity(0.4))),
        child: Center(child: Text('$step', style: TextStyle(color: _dogGold, fontWeight: FontWeight.bold, fontSize: 13))),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(timing, style: TextStyle(color: _dogGold, fontSize: 11, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(vaccine, style: TextStyle(color: _textPrimary, fontSize: 13)),
      ])),
    ]),
  );
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime? date;
  final VoidCallback onTap;
  const _DateField({required this.label, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: date != null ? _dogGold.withOpacity(0.5) : _border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(color: _textHint, fontSize: 11)),
        const SizedBox(height: 4),
        Row(children: [
          Icon(Icons.calendar_today_outlined, size: 14, color: date != null ? _dogGold : _textHint),
          const SizedBox(width: 6),
          Text(
            date != null ? '${date!.day}/${date!.month}/${date!.year}' : 'Tap to select',
            style: TextStyle(color: date != null ? _textPrimary : _textHint, fontWeight: date != null ? FontWeight.w600 : FontWeight.normal, fontSize: 13),
          ),
        ]),
      ]),
    ),
  );
}
