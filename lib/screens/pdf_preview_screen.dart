import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../models/inspection_report.dart';
import '../services/pdf_service.dart';

class PdfPreviewScreen extends StatefulWidget {
  const PdfPreviewScreen({super.key, required this.report});

  final InspectionReport report;

  @override
  State<PdfPreviewScreen> createState() => _PdfPreviewScreenState();
}

class _PdfPreviewScreenState extends State<PdfPreviewScreen> {
  late final Future<Uint8List> _pdfFuture;

  @override
  void initState() {
    super.initState();
    _pdfFuture = PdfService.generateInspectionReportPdf(
      widget.report,
    ).timeout(const Duration(seconds: 30));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDFプレビュー'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF071A33),
        elevation: 0,
        surfaceTintColor: Colors.white,
      ),
      body: FutureBuilder<Uint8List>(
        future: _pdfFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _PdfErrorView(error: snapshot.error);
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('PDFを作成しています...'),
                ],
              ),
            );
          }

          final pdfBytes = snapshot.data!;
          return PdfPreview(
            build: (_) => pdfBytes,
            pdfFileName: '材料受入検査表.pdf',
            canChangeOrientation: false,
            canChangePageFormat: false,
            canDebug: false,
          );
        },
      ),
    );
  }
}

class _PdfErrorView extends StatelessWidget {
  const _PdfErrorView({required this.error});

  final Object? error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Color(0xFFD32F2F),
              size: 42,
            ),
            const SizedBox(height: 12),
            const Text(
              'PDFの作成に失敗しました',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF5C6675)),
            ),
          ],
        ),
      ),
    );
  }
}
