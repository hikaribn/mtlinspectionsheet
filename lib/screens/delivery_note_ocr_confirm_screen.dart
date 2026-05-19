import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/appearance_check.dart';
import '../models/delivery_note_ocr_result.dart';
import '../models/inspection_item.dart';
import '../models/inspection_report.dart';
import 'inspection_item_list_screen.dart';

class DeliveryNoteOcrConfirmScreen extends StatefulWidget {
  const DeliveryNoteOcrConfirmScreen({
    super.key,
    required this.report,
    required this.result,
  });

  final InspectionReport report;
  final DeliveryNoteOcrResult result;

  @override
  State<DeliveryNoteOcrConfirmScreen> createState() =>
      _DeliveryNoteOcrConfirmScreenState();
}

class _DeliveryNoteOcrConfirmScreenState
    extends State<DeliveryNoteOcrConfirmScreen> {
  static final _dateFormat = DateFormat('yyyy/MM/dd');

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _deliveryDateController;
  late List<_OcrLineControllers> _lineControllers;

  @override
  void initState() {
    super.initState();
    _deliveryDateController = TextEditingController(
      text: widget.result.deliveryDate == null
          ? ''
          : _dateFormat.format(widget.result.deliveryDate!),
    );
    _lineControllers = widget.result.lines
        .map(_OcrLineControllers.fromLine)
        .toList();
    if (_lineControllers.isEmpty) {
      _lineControllers.add(_OcrLineControllers.empty());
    }
  }

  @override
  void dispose() {
    _deliveryDateController.dispose();
    for (final line in _lineControllers) {
      line.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFF4FAFF),
      appBar: AppBar(
        title: const Text('OCR結果確認'),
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
          child: Form(
            key: _formKey,
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 110),
              children: [
                _SectionCard(
                  title: '納品日候補',
                  icon: Icons.calendar_month_rounded,
                  children: [
                    TextFormField(
                      controller: _deliveryDateController,
                      decoration: _inputDecoration('納品日 yyyy/MM/dd'),
                      validator: _optionalDateValidator,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Text(
                      '明細候補',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF071A33),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _addCandidateLine,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('候補行を追加'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (var index = 0; index < _lineControllers.length; index++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _OcrLineCard(
                      index: index,
                      controllers: _lineControllers[index],
                      onDelete: () => _removeCandidateLine(index),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(18, 10, 18, 16),
        child: SizedBox(
          height: 56,
          child: FilledButton.icon(
            onPressed: _applyToInspectionItems,
            icon: const Icon(Icons.playlist_add_check_rounded),
            label: const Text('検査明細に反映'),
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
    );
  }

  String? _optionalDateValidator(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return null;
    }
    return _tryParseDate(text) == null ? 'yyyy/MM/ddで入力してください' : null;
  }

  void _addCandidateLine() {
    setState(() => _lineControllers.add(_OcrLineControllers.empty()));
  }

  void _removeCandidateLine(int index) {
    if (_lineControllers.length == 1) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('候補行は1件以上必要です')));
      return;
    }
    setState(() {
      final removed = _lineControllers.removeAt(index);
      removed.dispose();
    });
  }

  void _applyToInspectionItems() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final now = DateTime.now();
    final deliveryDate = _tryParseDate(_deliveryDateController.text.trim());
    final existingItems = widget.report.items
        .map((item) => item.copy())
        .toList();
    final newItems = <InspectionItem>[];

    for (final controllers in _lineControllers) {
      final steelType = controllers.steelType.text.trim();
      final diameter = controllers.diameter.text.trim();
      final length = double.tryParse(controllers.length.text.trim());
      final quantity = int.tryParse(controllers.quantity.text.trim());
      final lotNumber = controllers.steelLotNumber.text.trim();
      final remarks = controllers.remarks.text.trim();

      final hasAnyValue =
          steelType.isNotEmpty ||
          diameter.isNotEmpty ||
          length != null ||
          quantity != null ||
          lotNumber.isNotEmpty ||
          remarks.isNotEmpty;
      if (!hasAnyValue) {
        continue;
      }

      newItems.add(
        InspectionItem(
          id: '${now.microsecondsSinceEpoch}-${newItems.length}',
          itemNo: existingItems.length + newItems.length + 1,
          steelType: steelType,
          diameter: diameter,
          length: length ?? 0,
          quantity: quantity ?? 0,
          sampleCount: 5,
          appearanceChecks: [
            for (var i = 0; i < 5; i++) AppearanceCheck(no: i + 1, result: '良'),
          ],
          deliveryNoteChecked: true,
          jisMarkChecked: true,
          millSheetChecked: true,
          steelLotNumber: lotNumber,
          judgment: '合格',
          remarks: remarks,
        ),
      );
    }

    if (newItems.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('反映できる候補行がありません')));
      return;
    }

    final updatedReport = widget.report.copyWith(
      deliveryDate: deliveryDate ?? widget.report.deliveryDate,
      receivingDate: deliveryDate ?? widget.report.receivingDate,
      items: [...existingItems, ...newItems],
      updatedAt: now,
    );
    context.read<InspectionReport>().replaceWith(updatedReport);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => InspectionItemListScreen(report: updatedReport),
      ),
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('OCR結果を検査明細に反映しました')));
  }

  DateTime? _tryParseDate(String text) {
    if (text.isEmpty) {
      return null;
    }
    try {
      return _dateFormat.parseStrict(text);
    } catch (_) {
      return null;
    }
  }
}

class _OcrLineCard extends StatelessWidget {
  const _OcrLineCard({
    required this.index,
    required this.controllers,
    required this.onDelete,
  });

  final int index;
  final _OcrLineControllers controllers;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: '候補 ${index + 1}',
      icon: Icons.receipt_long_rounded,
      trailing: IconButton(
        tooltip: '候補行を削除',
        onPressed: onDelete,
        icon: const Icon(Icons.delete_outline_rounded),
        color: const Color(0xFFD32F2F),
      ),
      children: [
        _FieldRow(
          children: [
            TextFormField(
              controller: controllers.steelType,
              decoration: _inputDecoration('種類'),
            ),
            TextFormField(
              controller: controllers.diameter,
              decoration: _inputDecoration('寸法'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _FieldRow(
          children: [
            TextFormField(
              controller: controllers.length,
              decoration: _inputDecoration('長さ'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            TextFormField(
              controller: controllers.quantity,
              decoration: _inputDecoration('本数合計'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: controllers.steelLotNumber,
          decoration: _inputDecoration('製鋼番号'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: controllers.remarks,
          decoration: _inputDecoration('備考'),
          minLines: 2,
          maxLines: 4,
        ),
      ],
    );
  }
}

class _OcrLineControllers {
  _OcrLineControllers({
    required this.steelType,
    required this.diameter,
    required this.length,
    required this.quantity,
    required this.steelLotNumber,
    required this.remarks,
  });

  factory _OcrLineControllers.fromLine(DeliveryNoteOcrLine line) {
    return _OcrLineControllers(
      steelType: TextEditingController(text: line.steelType),
      diameter: TextEditingController(text: line.diameter),
      length: TextEditingController(
        text: line.length == null ? '' : line.length!.toStringAsFixed(2),
      ),
      quantity: TextEditingController(
        text: line.quantity == null ? '' : line.quantity.toString(),
      ),
      steelLotNumber: TextEditingController(text: line.steelLotNumber),
      remarks: TextEditingController(text: line.remarks),
    );
  }

  factory _OcrLineControllers.empty() {
    return _OcrLineControllers.fromLine(DeliveryNoteOcrLine());
  }

  final TextEditingController steelType;
  final TextEditingController diameter;
  final TextEditingController length;
  final TextEditingController quantity;
  final TextEditingController steelLotNumber;
  final TextEditingController remarks;

  void dispose() {
    steelType.dispose();
    diameter.dispose();
    length.dispose();
    quantity.dispose();
    steelLotNumber.dispose();
    remarks.dispose();
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < children.length; index++) ...[
          if (index > 0) const SizedBox(width: 12),
          Expanded(child: children[index]),
        ],
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
    this.trailing,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;
  final Widget? trailing;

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
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFE7F2FF),
                ),
                child: Icon(icon, color: const Color(0xFF1264C8), size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(0xFF071A33),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

InputDecoration _inputDecoration(String labelText) {
  return InputDecoration(
    labelText: labelText,
    filled: true,
    fillColor: const Color(0xFFF8FBFF),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFDCEBFA)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFF1264C8), width: 1.6),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFD32F2F)),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFD32F2F), width: 1.6),
    ),
  );
}
