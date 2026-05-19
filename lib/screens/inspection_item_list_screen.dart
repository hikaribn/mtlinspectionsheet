import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/inspection_item.dart';
import '../models/inspection_report.dart';
import '../services/local_storage_service.dart';
import '../widgets/app_nav_bar.dart';
import 'delivery_note_ocr_screen.dart';
import 'inspection_detail_input_screen.dart';
import 'inspection_item_edit_screen.dart';
import 'pdf_preview_screen.dart';
import 'report_overview_screen.dart';

class InspectionItemListScreen extends StatefulWidget {
  const InspectionItemListScreen({super.key, required this.report});

  final InspectionReport report;

  @override
  State<InspectionItemListScreen> createState() =>
      _InspectionItemListScreenState();
}

class _InspectionItemListScreenState extends State<InspectionItemListScreen> {
  static final _dateFormat = DateFormat('yyyy/MM/dd');
  late InspectionReport _report;

  @override
  void initState() {
    super.initState();
    _report = widget.report.copy();
  }

  @override
  Widget build(BuildContext context) {
    final items = [..._report.items]
      ..sort((a, b) => a.itemNo.compareTo(b.itemNo));

    return Scaffold(
      backgroundColor: const Color(0xFFF4FAFF),
      appBar: AppBar(
        title: const Text(
          '検査結果一覧',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        actions: [
          TextButton.icon(
            onPressed: () => _saveReport(),
            icon: const Icon(Icons.save_alt_rounded),
            label: const Text('保存'),
            style: TextButton.styleFrom(foregroundColor: Colors.white),
          ),
        ],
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
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 168),
            children: [
              _OverviewCard(report: _report, dateFormat: _dateFormat),
              const SizedBox(height: 14),
              _OcrLaunchButton(onPressed: _openOcrScreen),
              const SizedBox(height: 18),
              if (items.isEmpty)
                const _EmptyMessage()
              else
                ...items.asMap().entries.map((entry) {
                  final item = entry.value;
                  final index = _report.items.indexWhere(
                    (candidate) => candidate.id == item.id,
                  );
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _InspectionItemCard(
                      item: item,
                      onTap: () => _editItem(index),
                      onDelete: () => _confirmDelete(index),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
              child: SizedBox(
                height: 56,
                child: FilledButton.icon(
                  onPressed: _openPdfPreview,
                  icon: const Icon(Icons.picture_as_pdf_rounded),
                  label: const Text('PDFプレビューへ進む'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1264C8),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
            AppNavBar(
              currentIndex: 3,
              onHomeTap: _goHome,
              onOverviewTap: _openOverview,
              onDetailTap: _openDetailInput,
              onListTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editItem(int index) async {
    if (index < 0 || index >= _report.items.length) {
      return;
    }

    final updatedItem = await Navigator.of(context).push<InspectionItem>(
      MaterialPageRoute<InspectionItem>(
        builder: (_) =>
            InspectionItemEditScreen(item: _report.items[index], index: index),
      ),
    );

    if (updatedItem == null || !mounted) {
      return;
    }

    setState(() {
      _report.updateItem(index, updatedItem, notify: true);
    });
    context.read<InspectionReport>().replaceWith(_report);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('明細を更新しました')));
  }

  Future<void> _confirmDelete(int index) async {
    if (index < 0 || index >= _report.items.length) {
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('確認'),
        content: const Text('この明細を削除しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              foregroundColor: Colors.white,
            ),
            child: const Text('削除'),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !mounted) {
      return;
    }

    setState(() {
      _report.removeInspectionItem(index);
    });
    context.read<InspectionReport>().replaceWith(_report);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('明細を削除しました')));
  }

  Future<void> _saveReport({bool showSnackBar = true}) async {
    final savedReport = _report.copyWith(updatedAt: DateTime.now());
    setState(() {
      _report = savedReport;
    });
    context.read<InspectionReport>().replaceWith(savedReport);

    await LocalStorageService.saveReport(savedReport);
    if (!mounted || !showSnackBar) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('保存しました')));
  }

  Future<void> _openPdfPreview() async {
    await _saveReport(showSnackBar: false);
    if (!mounted) {
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PdfPreviewScreen(report: _report.copy()),
      ),
    );
  }

  void _goHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _openOverview() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReportOverviewScreen(initialReport: _report.copy()),
      ),
    );
  }

  void _openDetailInput() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InspectionDetailInputScreen(report: _report.copy()),
      ),
    );
  }

  void _openOcrScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DeliveryNoteOcrScreen(report: _report.copy()),
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.report, required this.dateFormat});

  final InspectionReport report;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140B4DA2),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.assignment_rounded, color: Color(0xFF1264C8)),
              const SizedBox(width: 8),
              Text(
                '概要情報',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFF071A33),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _OverviewLine(label: '材料名', value: report.materialName),
          _OverviewLine(label: '物件名', value: report.projectName),
          _OverviewLine(
            label: '納入日',
            value: dateFormat.format(report.receivingDate),
          ),
          _OverviewLine(label: '明細件数', value: '${report.items.length}件'),
        ],
      ),
    );
  }
}

class _OverviewLine extends StatelessWidget {
  const _OverviewLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF687284)),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(
                color: Color(0xFF071A33),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OcrLaunchButton extends StatelessWidget {
  const _OcrLaunchButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.document_scanner_rounded),
        label: const Text('OCRで明細追加'),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF1264C8),
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFFB8D8FF)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

class _InspectionItemCard extends StatelessWidget {
  const _InspectionItemCard({
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  final InspectionItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      elevation: 6,
      shadowColor: const Color(0x140B4DA2),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'No.${item.itemNo}',
                          style: const TextStyle(
                            color: Color(0xFF1264C8),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(width: 10),
                        _JudgmentBadge(judgment: item.judgment),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${item.steelType} ${item.diameter} × ${item.length.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: const Color(0xFF071A33),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '納入数量：${item.quantity}',
                      style: const TextStyle(color: Color(0xFF5C6675)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '製鋼番号：${item.steelLotNumber.isEmpty ? '-' : item.steelLotNumber}',
                      style: const TextStyle(color: Color(0xFF5C6675)),
                    ),
                    const SizedBox(height: 10),
                    _AppearanceSummary(item: item),
                    const SizedBox(height: 8),
                    _DocumentCheckSummary(item: item),
                  ],
                ),
              ),
              IconButton(
                tooltip: '削除',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
                color: const Color(0xFFD32F2F),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppearanceSummary extends StatelessWidget {
  const _AppearanceSummary({required this.item});

  final InspectionItem item;

  @override
  Widget build(BuildContext context) {
    final checks = item.appearanceChecks.isEmpty
        ? InspectionItem.defaultAppearanceChecks()
        : item.appearanceChecks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '外見検査',
          style: TextStyle(
            color: Color(0xFF687284),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: checks
              .map(
                (check) => _ResultChip(
                  label: 'No.${check.no}',
                  value: check.result,
                  isGood: check.result == '良',
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _DocumentCheckSummary extends StatelessWidget {
  const _DocumentCheckSummary({required this.item});

  final InspectionItem item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '書類確認',
          style: TextStyle(
            color: Color(0xFF687284),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _CheckChip(label: '納品書', checked: item.deliveryNoteChecked),
            _CheckChip(label: 'JISマーク', checked: item.jisMarkChecked),
            _CheckChip(label: '材料検査証明書', checked: item.millSheetChecked),
          ],
        ),
      ],
    );
  }
}

class _ResultChip extends StatelessWidget {
  const _ResultChip({
    required this.label,
    required this.value,
    required this.isGood,
  });

  final String label;
  final String value;
  final bool isGood;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: isGood ? const Color(0xFFEAF8EF) : const Color(0xFFFFECEB),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isGood ? const Color(0xFFB7E4C7) : const Color(0xFFFFC5C0),
        ),
      ),
      child: Text(
        '$label：$value',
        style: TextStyle(
          color: isGood ? const Color(0xFF15803D) : const Color(0xFFD32F2F),
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _CheckChip extends StatelessWidget {
  const _CheckChip({required this.label, required this.checked});

  final String label;
  final bool checked;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: checked ? const Color(0xFFE7F2FF) : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: checked ? const Color(0xFFB8D8FF) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            checked ? Icons.check_circle_rounded : Icons.remove_circle_outline,
            size: 15,
            color: checked ? const Color(0xFF1264C8) : const Color(0xFF9CA3AF),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: checked
                  ? const Color(0xFF1264C8)
                  : const Color(0xFF6B7280),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _JudgmentBadge extends StatelessWidget {
  const _JudgmentBadge({required this.judgment});

  final String judgment;

  @override
  Widget build(BuildContext context) {
    final isPassed = judgment == '合格';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isPassed ? const Color(0xFFEAF8EF) : const Color(0xFFFFECEB),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        judgment,
        style: TextStyle(
          color: isPassed ? const Color(0xFF15803D) : const Color(0xFFD32F2F),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 42),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFDCEBFA)),
      ),
      child: const Center(
        child: Text('明細が登録されていません', style: TextStyle(color: Color(0xFF5C6675))),
      ),
    );
  }
}
