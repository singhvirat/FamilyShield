import 'dart:async';

import 'package:familyshield/app/di/app_providers.dart';
import 'package:familyshield/app/theme/app_colors.dart';
import 'package:familyshield/core/result/result.dart';
import 'package:familyshield/features/scan_image/data/ocr_service.dart';
import 'package:familyshield/l10n/generated/app_localizations.dart';
import 'package:familyshield/shared/widgets/common_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// S06 / S06b — Screenshot Scanner using Android System Photo Picker
/// (zero READ_MEDIA_IMAGES permission) + on-device ML Kit OCR (Latin +
/// Devanagari) + mandatory editable user review screen before analysis.
class ScreenshotScanScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ScreenshotScanScreen> createState() =>
      _ScreenshotScanScreenState();
}

class _ScreenshotScanScreenState extends ConsumerState<ScreenshotScanScreen> {
  final ImagePicker _picker = ImagePicker();
  final OnDeviceOcrService _ocr = OnDeviceOcrService();
  final TextEditingController _textController = TextEditingController();

  bool _extracting = false;
  bool _scanning = false;
  bool _hasExtracted = false;
  bool _lowQuality = false;
  String? _error;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickAndExtract(ImageSource source) async {
    setState(() {
      _extracting = true;
      _error = null;
    });
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1800,
        imageQuality: 90,
      );
      if (file == null) {
        if (mounted) setState(() => _extracting = false);
        return;
      }

      final outcome = await _ocr.extractFromPath(file.path);
      if (!mounted) return;

      switch (outcome) {
        case Ok(value: final extracted):
          if (extracted.text.trim().isEmpty) {
            setState(() {
              _extracting = false;
              _error = 'No readable text found. Try a clearer screenshot or paste the message.';
            });
            return;
          }
          _textController.text = extracted.text;
          setState(() {
            _extracting = false;
            _hasExtracted = true;
            _lowQuality = extracted.looksLowQuality;
          });
        case Err():
          setState(() {
            _extracting = false;
            _error = 'Could not read text from this photo on your phone. Please try again.';
          });
      }
    } on Object {
      if (mounted) {
        setState(() {
          _extracting = false;
          _error = 'Could not open photo picker or camera.';
        });
      }
    }
  }

  Future<void> _analyzeReviewedText() async {
    final reviewed = _textController.text.trim();
    if (reviewed.isEmpty || _scanning) return;

    setState(() {
      _scanning = true;
      _error = null;
    });
    final lang = ref.read(localeProvider);
    final outcome = await ref
        .read(scanRepositoryProvider)
        .scanImageOcrText(
          extractedText: reviewed,
          language: lang,
          ocrConfidence: _lowQuality ? 0.55 : 0.88,
        );
    if (!mounted) return;

    switch (outcome) {
      case Ok(value: final scanResult):
        setState(() => _scanning = false);
        ref.read(activeScanProvider.notifier).result = scanResult;
        unawaited(context.push('/result'));
      case Err():
        setState(() {
          _scanning = false;
          _error = 'Could not complete the check right now. Treat unknown messages carefully.';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final error = _error;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(l10n.screenshot),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: LanguageSwitchPill(),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            SurfaceCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.lock_outline, color: AppColors.primaryNavy),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Text is read on your phone only. Your photo is never uploaded or saved.',
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (error != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.riskSuspiciousContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  error,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.riskSuspiciousDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _extracting
                        ? null
                        : () => _pickAndExtract(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Choose photo'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _extracting
                        ? null
                        : () => _pickAndExtract(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Camera'),
                  ),
                ),
              ],
            ),
            if (_extracting) ...[
              const SizedBox(height: 20),
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 8),
              Text(
                'Reading text on your phone...',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
            if (_hasExtracted) ...[
              const SizedBox(height: 16),
              if (_lowQuality) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.riskSuspiciousContainer,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.riskSuspicious.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.riskSuspicious,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Some words may be blurry. Please double-check links and numbers before checking.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.riskSuspiciousDark,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Review and fix text before checking',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _textController,
                      maxLines: 6,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _scanning ? null : _analyzeReviewedText,
                icon: const Icon(Icons.verified_user_outlined),
                label: Text(_scanning ? 'Checking...' : 'Check This Text'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
