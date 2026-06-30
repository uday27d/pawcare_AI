import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants.dart';
import '../../../data/api_service.dart';

// Color aliases — accessible by all classes in this file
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


class ScanScreen extends StatefulWidget {
  final int petId;
  const ScanScreen({super.key, required this.petId});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  Uint8List? _imageBytes;
  String? _result;
  bool _loading = false;
  String _species = 'dog';
  Map? _pet;

  @override
  void initState() {
    super.initState();
    _loadPet();
  }

  Future<void> _loadPet() async {
    try {
      final res = await ApiService().getPet(widget.petId);
      if (res['success'] == true) {
        setState(() {
          _pet = res['data'];
          _species = _pet!['species'] ?? 'dog';
        });
      }
    } catch (_) {}
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 75, maxWidth: 1024);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() { _imageBytes = bytes; _result = null; });
    await _analyze();
  }

  Future<void> _analyze() async {
    if (_imageBytes == null) return;
    setState(() => _loading = true);
    try {
      final base64Str = base64Encode(_imageBytes!);
      final res = await ApiService().scanPetPhoto({
        'pet_id': widget.petId,
        'image_base64': base64Str,
        'species': _species,
      });
      if (res['success'] == true) {
        setState(() => _result = res['data']['scan_result']);
      }
    } catch (e) {
      setState(() => _result = 'Error: Could not analyze image. Check your connection.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(title: const Text('AI Photo Scan 📷')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _secondary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _secondary.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Text('📷', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('AI Visual Health Scan', style: TextStyle(color: _textPrimary, fontWeight: FontWeight.bold, fontSize: 14)),
                        Text('Take or upload a photo of ${_pet?['name'] ?? 'your pet'} — AI will analyse visible signs.', style: TextStyle(color: _textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            GestureDetector(
              onTap: () => _showSourceDialog(),
              child: Container(
                height: 260,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _imageBytes != null ? _secondary : _border, width: _imageBytes != null ? 2 : 1),
                ),
                child: _imageBytes != null
                    ? ClipRRect(borderRadius: BorderRadius.circular(15), child: Image.memory(_imageBytes!, fit: BoxFit.cover))
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 72, height: 72,
                            decoration: BoxDecoration(color: _secondary.withOpacity(0.15), shape: BoxShape.circle),
                            child: Icon(Icons.camera_alt_outlined, color: _secondary, size: 32),
                          ),
                          const SizedBox(height: 14),
                          Text('Tap to take or upload photo', style: TextStyle(color: _textSecondary, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 4),
                          Text('Best in good lighting, showing full body or face', style: TextStyle(color: _textHint, fontSize: 12)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt, size: 18),
                    label: const Text('Camera'),
                    style: OutlinedButton.styleFrom(foregroundColor: _secondary, side: BorderSide(color: _secondary)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library, size: 18),
                    label: const Text('Gallery'),
                    style: OutlinedButton.styleFrom(foregroundColor: _accent, side: BorderSide(color: _accent)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            if (_loading)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)),
                child: Column(
                  children: [
                    CircularProgressIndicator(color: _secondary),
                    const SizedBox(height: 14),
                    Text('AI is analyzing your photo...', style: TextStyle(color: _textSecondary)),
                    const SizedBox(height: 4),
                    Text('This may take a few seconds', style: TextStyle(color: _textHint, fontSize: 12)),
                  ],
                ),
              )
            else if (_result != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: _secondary.withOpacity(0.08), borderRadius: BorderRadius.circular(14), border: Border.all(color: _secondary.withOpacity(0.35))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.smart_toy_rounded, color: _secondary, size: 20),
                        const SizedBox(width: 8),
                        Text('AI Scan Result', style: TextStyle(color: _secondary, fontWeight: FontWeight.bold, fontSize: 15)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(_result!, style: TextStyle(color: _textPrimary, fontSize: 13, height: 1.6)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: _riskModerate.withOpacity(0.08), borderRadius: BorderRadius.circular(10)),
                child: Text('⚠️ Visual scans are AI estimates only. Always confirm with a licensed veterinarian.', style: TextStyle(color: _textSecondary, fontSize: 11)),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _showSourceDialog(),
                  style: ElevatedButton.styleFrom(backgroundColor: _surface),
                  child: Text('Scan Another Photo', style: TextStyle(color: _primary)),
                ),
              ),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: _border, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            Text('Select Image Source', style: TextStyle(color: _textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            ListTile(
              leading: Icon(Icons.camera_alt, color: _secondary),
              title: Text('Take Photo', style: TextStyle(color: _textPrimary)),
              onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); },
            ),
            ListTile(
              leading: Icon(Icons.photo_library, color: _accent),
              title: Text('Choose from Gallery', style: TextStyle(color: _textPrimary)),
              onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); },
            ),
          ],
        ),
      ),
    );
  }
}
