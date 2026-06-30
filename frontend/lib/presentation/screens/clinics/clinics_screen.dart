import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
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

class ClinicsScreen extends StatefulWidget {
  const ClinicsScreen({super.key});
  @override
  State<ClinicsScreen> createState() => _ClinicsScreenState();
}

class _ClinicsScreenState extends State<ClinicsScreen> {
  List _clinics = [];
  List _filtered = [];
  bool _loading = true;
  String? _error;
  bool _show24hrOnly = false;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtrl.addListener(_applyFilter);
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await ApiService().getClinics();
      if (res['success'] == true) { _clinics = res['data'] ?? []; _applyFilter(); }
    } catch (e) { setState(() => _error = 'Could not load clinics. Check connection.'); }
    finally { if (mounted) setState(() => _loading = false); }
  }

  void _applyFilter() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = _clinics.where((c) {
        final match24 = !_show24hrOnly || c['is_24hr'] == 1 || c['is_24hr'] == true;
        final matchQ = q.isEmpty || (c['name'] ?? '').toLowerCase().contains(q) || (c['address'] ?? '').toLowerCase().contains(q);
        return match24 && matchQ;
      }).toList();
    });
  }

  Future<void> _call(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    final count24hr = _clinics.where((c) => c['is_24hr'] == 1 || c['is_24hr'] == true).length;
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: Row(mainAxisSize: MainAxisSize.min, children: [
          const Text('🏥', style: TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          const Text('Vet Clinics'),
        ]),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: _primary))
          : _error != null
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.error_outline, color: _riskCritical, size: 48),
                  const SizedBox(height: 12),
                  Text(_error!, style: TextStyle(color: _textSecondary)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _load, child: const Text('Retry')),
                ]))
              : Column(children: [
                  // Search + filter header
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    color: _bg,
                    child: Column(children: [
                      TextField(
                        controller: _searchCtrl,
                        style: TextStyle(color: _textPrimary, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Search clinics or area...',
                          hintStyle: TextStyle(color: _textHint, fontSize: 13),
                          prefixIcon: Icon(Icons.search_rounded, color: _textHint, size: 20),
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(children: [
                        GestureDetector(
                          onTap: () { setState(() => _show24hrOnly = !_show24hrOnly); _applyFilter(); },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: _show24hrOnly ? _riskCritical.withOpacity(0.15) : _surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: _show24hrOnly ? _riskCritical : _border, width: _show24hrOnly ? 1.5 : 1),
                            ),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.access_time_filled, color: _show24hrOnly ? _riskCritical : _textSecondary, size: 14),
                              const SizedBox(width: 5),
                              Text('24HR Only ($count24hr)', style: TextStyle(color: _show24hrOnly ? _riskCritical : _textSecondary, fontSize: 12, fontWeight: _show24hrOnly ? FontWeight.bold : FontWeight.normal)),
                            ]),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('${_filtered.length} clinic${_filtered.length != 1 ? 's' : ''}', style: TextStyle(color: _textHint, fontSize: 12)),
                      ]),
                    ]),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _load,
                      color: _primary,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        children: [
                          // Emergency notice
                          Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(color: _riskCritical.withOpacity(0.1), borderRadius: BorderRadius.circular(14), border: Border.all(color: _riskCritical.withOpacity(0.4))),
                            child: Row(children: [
                              const Text('🚨', style: TextStyle(fontSize: 22)),
                              const SizedBox(width: 12),
                              Expanded(child: Text('In case of emergency, call the clinic immediately. Do not wait for symptoms to worsen.', style: TextStyle(color: _textSecondary, fontSize: 12))),
                            ]),
                          ),
                          if (_filtered.isEmpty)
                            Center(child: Padding(
                              padding: const EdgeInsets.all(40),
                              child: Column(children: [
                                const Text('🏥', style: TextStyle(fontSize: 40)),
                                const SizedBox(height: 12),
                                Text('No clinics found', style: TextStyle(color: _textSecondary, fontSize: 14)),
                              ]),
                            ))
                          else
                            ..._filtered.map((c) => _ClinicCard(clinic: c, onCall: _call)),
                        ],
                      ),
                    ),
                  ),
                ]),
    );
  }
}

class _ClinicCard extends StatelessWidget {
  final Map clinic;
  final Function(String) onCall;
  const _ClinicCard({required this.clinic, required this.onCall});

  @override
  Widget build(BuildContext context) {
    final is24hr = clinic['is_24hr'] == 1 || clinic['is_24hr'] == true;
    final rating = clinic['rating'];
    final borderColor = is24hr ? _riskCritical.withOpacity(0.35) : _border;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: is24hr ? [BoxShadow(color: _riskCritical.withOpacity(0.07), blurRadius: 12)] : null,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [_primary.withOpacity(0.08), _card], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18)),
            ),
            child: Row(children: [
              Container(width: 46, height: 46, decoration: BoxDecoration(color: _primary.withOpacity(0.12), shape: BoxShape.circle, border: Border.all(color: _primary.withOpacity(0.3))), child: const Center(child: Text('🏥', style: TextStyle(fontSize: 22)))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(clinic['name'] ?? '', style: TextStyle(color: _textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
                if (clinic['specialization'] != null) Text(clinic['specialization'], style: TextStyle(color: _textSecondary, fontSize: 12)),
              ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                if (is24hr) Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: _riskCritical.withOpacity(0.15), borderRadius: BorderRadius.circular(8), border: Border.all(color: _riskCritical.withOpacity(0.4))),
                  child: Text('24HR', style: TextStyle(color: _riskCritical, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
                if (rating != null) ...[
                  const SizedBox(height: 4),
                  Row(children: [Icon(Icons.star_rounded, size: 13, color: _dogGold), const SizedBox(width: 2), Text('$rating', style: TextStyle(color: _dogGold, fontSize: 12, fontWeight: FontWeight.bold))]),
                ],
              ]),
            ]),
          ),
          if (clinic['address'] != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(children: [
                Icon(Icons.location_on_outlined, size: 14, color: _textHint),
                const SizedBox(width: 6),
                Expanded(child: Text(clinic['address'], style: TextStyle(color: _textSecondary, fontSize: 12))),
              ]),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: clinic['phone'] != null ? () => onCall(clinic['phone']) : null,
                icon: const Icon(Icons.call, size: 16),
                label: Text(clinic['phone'] ?? 'No phone available'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
