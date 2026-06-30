import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants.dart';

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

class ResultScreen extends StatelessWidget {
  final Map<String, dynamic> result;
  const ResultScreen({super.key, required this.result});

  String _riskEmoji(String level) {
    switch (level.toLowerCase()) {
      case 'critical': return '🚨';
      case 'high': return '⚠️';
      case 'moderate': return '🔶';
      default: return '✅';
    }
  }

  String _riskMessage(String level) {
    switch (level.toLowerCase()) {
      case 'critical': return 'Rush to the vet immediately!';
      case 'high': return 'Visit the vet as soon as possible';
      case 'moderate': return 'Monitor closely and consult a vet soon';
      default: return 'Your pet seems to be doing okay';
    }
  }

  @override
  Widget build(BuildContext context) {
    final level = result['risk_level'] ?? 'low';
    final score = result['risk_score'] ?? 0;
    final tips = List<String>.from(result['first_aid_tips'] ?? []);
    final aiDiagnosis = result['ai_diagnosis'] as String?;
    final color = riskColor(level);
    final isCritical = level == 'critical';

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(title: const Text('Assessment Result 🩺')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Risk level hero card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [color.withOpacity(0.22), color.withOpacity(0.08)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: color.withOpacity(0.5), width: 1.5),
                boxShadow: [BoxShadow(color: color.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 4))],
              ),
              child: Column(children: [
                Text(_riskEmoji(level), style: const TextStyle(fontSize: 52)),
                const SizedBox(height: 10),
                Text(level.toUpperCase(), style: TextStyle(color: color, fontSize: 30, fontWeight: FontWeight.bold, letterSpacing: 3)),
                const SizedBox(height: 4),
                Text('Risk Level', style: TextStyle(color: color.withOpacity(0.7), fontSize: 13)),
                const SizedBox(height: 12),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.3))),
                    child: Text('Score: $score pts', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                ]),
                const SizedBox(height: 10),
                Text(_riskMessage(level), style: TextStyle(color: color.withOpacity(0.85), fontSize: 13, fontWeight: FontWeight.w500)),
              ]),
            ),
            const SizedBox(height: 20),

            // AI Diagnosis
            if (aiDiagnosis != null && aiDiagnosis.isNotEmpty) ...[
              _SectionHeader(title: '🤖 AI Assessment', color: _accent),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: _accent.withOpacity(0.07), borderRadius: BorderRadius.circular(14), border: Border.all(color: _accent.withOpacity(0.3))),
                child: Text(aiDiagnosis, style: TextStyle(color: _textPrimary, fontSize: 14, height: 1.55)),
              ),
              const SizedBox(height: 20),
            ],

            // First Aid Tips
            if (tips.isNotEmpty) ...[
              _SectionHeader(title: '🩹 First Aid Guidance', color: _primary),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)),
                child: Column(
                  children: tips.asMap().entries.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        width: 22, height: 22, margin: const EdgeInsets.only(top: 1),
                        decoration: BoxDecoration(color: _primary.withOpacity(0.15), shape: BoxShape.circle),
                        child: Center(child: Text('${e.key + 1}', style: TextStyle(color: _primary, fontSize: 11, fontWeight: FontWeight.bold))),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(e.value, style: TextStyle(color: _textPrimary, fontSize: 13, height: 1.5))),
                    ]),
                  )).toList(),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Disclaimer
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: _riskModerate.withOpacity(0.07), borderRadius: BorderRadius.circular(12), border: Border.all(color: _riskModerate.withOpacity(0.3))),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.info_outline, color: _riskModerate, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text('This AI assessment is for educational purposes only. It does not replace professional veterinary diagnosis.', style: TextStyle(color: _textSecondary, fontSize: 11))),
              ]),
            ),
            const SizedBox(height: 20),

            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.pop(),
                  style: OutlinedButton.styleFrom(foregroundColor: _textPrimary, side: BorderSide(color: _border), padding: const EdgeInsets.symmetric(vertical: 13)),
                  child: const Text('← Back'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => context.go('/clinics'),
                  icon: const Icon(Icons.local_hospital_rounded, size: 16),
                  label: const Text('Find Vet'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isCritical ? _riskCritical : _primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Color color;
  const _SectionHeader({required this.title, required this.color});
  @override
  Widget build(BuildContext context) => Row(children: [
    Container(width: 3, height: 16, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
    const SizedBox(width: 8),
    Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 15)),
  ]);
}
