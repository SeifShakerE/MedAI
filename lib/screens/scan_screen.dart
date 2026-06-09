import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/scan_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  File? _image;

  static const bool showAnnotatedImageSection = false;
  static const bool showRawApiSection = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _buildFullUrl(String path) {
    if (path.startsWith('http')) return path;
    return 'https://oncoscanai.somee.com$path';
  }

  String _resultTitle(ScanProvider scanProvider) {
    final scan = scanProvider.latestScan!;
    if (scan.hasTumor && scan.detectionCount > 0) {
      return 'Suspicious Lesion(s) Detected';
    }
    if (scan.hasTumor && scan.detectionCount == 0) {
      return 'Suspicious Pathology Detected';
    }
    return 'No Suspicious Lesion Detected';
  }

  Color _resultColor(ScanProvider scanProvider) {
    final scan = scanProvider.latestScan!;
    return scan.hasTumor ? AppTheme.danger : AppTheme.success;
  }

  String _resultSummary(ScanProvider scanProvider) {
    final scan = scanProvider.latestScan!;

    if (scan.hasTumor && scan.detectionCount > 0) {
      return 'AI screening suggests suspicious pathology and localized lesion candidates were identified.';
    }

    if (scan.hasTumor && scan.detectionCount == 0) {
      return 'AI screening suggests suspicious pathology, but no localized lesion was identified in the detection stage.';
    }

    return 'AI screening did not identify suspicious pathology in this image.';
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _image = File(picked.path));
    }
  }

  Future<void> _analyze() async {
    final scanProvider = context.read<ScanProvider>();
    final auth = context.read<AuthProvider>();

    if (_image == null || auth.user == null) return;

    final message = await scanProvider.scanLimitMessage(
      email: auth.user!.email,
      isEnterprise: auth.user!.isEnterprise,
    );

    if (message != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      return;
    }

    await scanProvider.performScan(_image!, auth.user!.email);
  }

  @override
  Widget build(BuildContext context) {
    final scanProvider = context.watch<ScanProvider>();
    final auth = context.watch<AuthProvider>();

    final hasResult = scanProvider.latestScan != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // HERO / EMPTY STATE
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.72),
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
                border: Border.all(
                  color: AppTheme.border.withOpacity(.8),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(.10),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppTheme.primaryBlue.withOpacity(.15),
                      ),
                    ),
                    child: const Icon(
                      Icons.center_focus_strong_rounded,
                      color: AppTheme.primaryBlue,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 18),
                  RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textDark,
                      ),
                      children: [
                        TextSpan(text: 'Inference Engine '),
                        TextSpan(
                          text: 'Ready',
                          style: TextStyle(color: AppTheme.primaryBlue),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Upload a standard high-resolution bone X-ray to begin. The AI will analyze cortical irregularities and provide an instant preliminary report.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // UPLOAD AREA
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 250,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppTheme.accentCyan,
                          width: 2.4,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        color: Colors.white,
                      ),
                      child: _image == null
                          ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 48,
                            color: AppTheme.primaryBlue,
                          ),
                          SizedBox(height: 14),
                          Text(
                            'Tap to upload X-ray',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textDark,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'PNG, JPG, or JPEG image',
                            style: TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      )
                          : Stack(
                        children: [
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: Image.file(
                                _image!,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          if (scanProvider.isLoading)
                            AnimatedBuilder(
                              animation: _controller,
                              builder: (context, child) => Positioned(
                                top: _controller.value * 230,
                                left: 0,
                                right: 0,
                                child: Container(
                                  height: 3,
                                  color: AppTheme.accentCyan,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // ACTION BAR STYLE
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 16,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              _image == null
                                  ? 'Upload an X-Ray scan to begin analysis...'
                                  : 'Selected image ready for AI inference.',
                              style: const TextStyle(
                                color: AppTheme.textMuted,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: (_image == null ||
                              scanProvider.isLoading ||
                              auth.user == null)
                              ? null
                              : _analyze,
                          icon: scanProvider.isLoading
                              ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                              : const Icon(Icons.cloud_upload_outlined),
                          label: Text(
                            scanProvider.isLoading
                                ? 'Analyzing...'
                                : 'Analyze X-Ray',
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (scanProvider.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      scanProvider.errorMessage!,
                      style: const TextStyle(color: AppTheme.danger),
                    ),
                  ),
                ),
              ),

            if (hasResult) ...[
              const SizedBox(height: 20),

              // RESULT CARD
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _resultTitle(scanProvider),
                        style: TextStyle(
                          fontSize: 28,
                          height: 1.2,
                          fontWeight: FontWeight.w900,
                          color: _resultColor(scanProvider),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _resultSummary(scanProvider),
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppTheme.textDark,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _MetricChip(
                            label: 'AI Confidence',
                            value:
                            '${(scanProvider.latestScan!.confidence * 100).toStringAsFixed(1)}%',
                          ),
                          _MetricChip(
                            label: 'Detections',
                            value:
                            '${scanProvider.latestScan!.detectionCount}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'AI Report',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: SelectableText(
                          scanProvider.latestScan!.report.trim().isNotEmpty
                              ? scanProvider.latestScan!.report
                              : 'Report is not available for this scan.',
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.5,
                            color: AppTheme.textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (showAnnotatedImageSection) ...[
                const SizedBox(height: 16),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Annotated / Segmented Image',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (scanProvider.latestScan!.visualizationPath != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.network(
                              _buildFullUrl(
                                scanProvider.latestScan!.visualizationPath!,
                              ),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Text('Failed to load annotated image.');
                              },
                            ),
                          )
                        else
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Text(
                              'Annotated image is not available for this scan.',
                              style: TextStyle(
                                color: AppTheme.textMuted,
                                fontSize: 15,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],

              if (showRawApiSection) ...[
                const SizedBox(height: 16),

                Card(
                  child: ExpansionTile(
                    title: const Text(
                      'Raw API Response',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: SelectableText(
                          scanProvider.rawResponse.toString(),
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final String label;
  final String value;

  const _MetricChip({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withOpacity(.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primaryBlue.withOpacity(.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.textDark,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}