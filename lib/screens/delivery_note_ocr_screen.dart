import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/inspection_report.dart';
import '../services/ocr_service.dart';
import 'delivery_note_ocr_confirm_screen.dart';

class DeliveryNoteOcrScreen extends StatefulWidget {
  const DeliveryNoteOcrScreen({super.key, required this.report});

  final InspectionReport report;

  @override
  State<DeliveryNoteOcrScreen> createState() => _DeliveryNoteOcrScreenState();
}

class _DeliveryNoteOcrScreenState extends State<DeliveryNoteOcrScreen> {
  final _imagePicker = ImagePicker();
  bool _isRecognizing = false;
  String _rawText = '';

  static const _sampleAssetPath =
      'assets/ocr_samples/delivery_note_sample_page_1.png';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FAFF),
      appBar: AppBar(
        title: const Text('納品書OCR'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF071A33),
        elevation: 0,
        surfaceTintColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFF4FAFF), Color(0xFFEAF5FF)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              _ActionCard(
                isRecognizing: _isRecognizing,
                onCameraTap: () => _pickAndRecognize(ImageSource.camera),
                onGalleryTap: () => _pickAndRecognize(ImageSource.gallery),
                onSampleTap: _recognizeSampleImage,
              ),
              const SizedBox(height: 18),
              _RawTextCard(rawText: _rawText, isRecognizing: _isRecognizing),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickAndRecognize(ImageSource source) async {
    if (_isRecognizing) {
      return;
    }

    final pickedImage = await _imagePicker.pickImage(
      source: source,
      imageQuality: 92,
    );
    if (pickedImage == null) {
      return;
    }

    setState(() => _isRecognizing = true);
    try {
      final rawText = await OcrService.recognizeTextFromImage(pickedImage.path);
      final result = OcrService.parseDeliveryNoteText(rawText);

      if (!mounted) {
        return;
      }

      setState(() {
        _rawText = rawText;
        _isRecognizing = false;
      });

      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DeliveryNoteOcrConfirmScreen(
            report: widget.report.copy(),
            result: result,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _isRecognizing = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('OCRに失敗しました: $error')));
    }
  }

  Future<void> _recognizeSampleImage() async {
    if (_isRecognizing) {
      return;
    }

    setState(() => _isRecognizing = true);
    try {
      final bytes = await rootBundle.load(_sampleAssetPath);
      final tempFile = File(
        '${Directory.systemTemp.path}/delivery_note_sample_page_1.png',
      );
      await tempFile.writeAsBytes(bytes.buffer.asUint8List(), flush: true);

      final rawText = await OcrService.recognizeTextFromImage(tempFile.path);
      final result = OcrService.parseDeliveryNoteText(rawText);

      if (!mounted) {
        return;
      }

      setState(() {
        _rawText = rawText;
        _isRecognizing = false;
      });

      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DeliveryNoteOcrConfirmScreen(
            report: widget.report.copy(),
            result: result,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _isRecognizing = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('サンプルOCRに失敗しました: $error')));
    }
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.isRecognizing,
    required this.onCameraTap,
    required this.onGalleryTap,
    required this.onSampleTap,
  });

  final bool isRecognizing;
  final VoidCallback onCameraTap;
  final VoidCallback onGalleryTap;
  final VoidCallback onSampleTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.document_scanner_rounded,
                color: Color(0xFF1264C8),
              ),
              const SizedBox(width: 8),
              Text(
                '納品書を読み取る',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFF071A33),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isRecognizing)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            FilledButton.icon(
              onPressed: onCameraTap,
              icon: const Icon(Icons.camera_alt_rounded),
              label: const Text('カメラで撮影する'),
              style: _buttonStyle(const Color(0xFF1264C8)),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onGalleryTap,
              icon: const Icon(Icons.photo_library_rounded),
              label: const Text('ギャラリーから選択する'),
              style: _buttonStyle(const Color(0xFF0F766E)),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onSampleTap,
              icon: const Icon(Icons.science_rounded),
              label: const Text('サンプル画像でOCRテスト'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF1264C8),
                side: const BorderSide(color: Color(0xFFB8D8FF)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
                minimumSize: const Size.fromHeight(54),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static ButtonStyle _buttonStyle(Color color) {
    return FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      minimumSize: const Size.fromHeight(54),
    );
  }
}

class _RawTextCard extends StatelessWidget {
  const _RawTextCard({required this.rawText, required this.isRecognizing});

  final String rawText;
  final bool isRecognizing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'OCR全文',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: const Color(0xFF071A33),
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 180),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FBFF),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFDCEBFA)),
            ),
            child: Text(
              isRecognizing
                  ? 'OCR実行中です...'
                  : rawText.isEmpty
                  ? '撮影または画像選択後、ここにOCR全文が表示されます。'
                  : rawText,
              style: const TextStyle(color: Color(0xFF5C6675), height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(24),
    boxShadow: const [
      BoxShadow(
        color: Color(0x140B4DA2),
        blurRadius: 22,
        offset: Offset(0, 10),
      ),
    ],
  );
}
