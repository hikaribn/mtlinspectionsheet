import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../models/inspection_report.dart';
import '../services/pdf_service.dart';
import '../widgets/inspection_item_card.dart';
import '../widgets/section_header.dart';

class InspectionFormScreen extends StatelessWidget {
  const InspectionFormScreen({super.key});

  static final _dateFormat = DateFormat('yyyy/MM/dd');

  @override
  Widget build(BuildContext context) {
    final report = context.watch<InspectionReport>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('材料受入検査表作成'),
        actions: [
          IconButton(
            tooltip: '入力をクリア',
            onPressed: report.clear,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionHeader(title: '基本情報'),
            const SizedBox(height: 12),
            _HeaderFields(report: report, dateFormat: _dateFormat),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(child: SectionHeader(title: '検査明細')),
                FilledButton.icon(
                  onPressed: report.addItem,
                  icon: const Icon(Icons.add),
                  label: const Text('明細追加'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...report.items.asMap().entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InspectionItemCard(
                  key: ValueKey('item-${report.formRevision}-${entry.key}'),
                  index: entry.key,
                  resetToken: report.formRevision,
                  item: entry.value.copy(),
                  canRemove: report.items.length > 1,
                  onChanged: (item) => report.updateItem(entry.key, item),
                  onRemove: () => report.removeItem(entry.key),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: ValueKey('note-${report.formRevision}'),
              initialValue: report.note,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: '備考',
                alignLabelWithHint: true,
              ),
              onChanged: (value) => report.updateHeader(note: value),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _previewPdf(context, report),
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('PDFをプレビュー・出力'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _previewPdf(
    BuildContext context,
    InspectionReport report,
  ) async {
    final snapshot = report.copy();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('PDFプレビュー')),
          body: PdfPreview(
            build: (_) => PdfService.buildInspectionReport(snapshot),
            pdfFileName: '材料受入検査表.pdf',
            canChangeOrientation: false,
            canChangePageFormat: false,
          ),
        ),
      ),
    );
  }
}

class _HeaderFields extends StatelessWidget {
  const _HeaderFields({required this.report, required this.dateFormat});

  final InspectionReport report;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ResponsiveFields(
          children: [
            TextFormField(
              key: ValueKey('materialName-${report.formRevision}'),
              initialValue: report.materialName,
              decoration: const InputDecoration(labelText: '材料名'),
              onChanged: (value) => report.updateHeader(materialName: value),
            ),
            TextFormField(
              key: ValueKey('projectName-${report.formRevision}'),
              initialValue: report.projectName,
              decoration: const InputDecoration(labelText: '物件名'),
              onChanged: (value) => report.updateHeader(projectName: value),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _ResponsiveFields(
          children: [
            _DateField(
              label: '納品日',
              value: report.deliveryDate,
              dateFormat: dateFormat,
              onChanged: (value) =>
                  report.updateHeader(deliveryDate: value, notify: true),
            ),
            _DateField(
              label: '納入日',
              value: report.receivingDate,
              dateFormat: dateFormat,
              onChanged: (value) =>
                  report.updateHeader(receivingDate: value, notify: true),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _ResponsiveFields(
          children: [
            TextFormField(
              key: ValueKey('managerStamp-${report.formRevision}'),
              initialValue: report.managerStamp.lowerText,
              decoration: const InputDecoration(labelText: '課長スタンプ下段'),
              onChanged: (value) => report.updateHeader(
                managerStamp: report.managerStamp.copyWith(lowerText: value),
              ),
            ),
            TextFormField(
              key: ValueKey('inspectorStamp-${report.formRevision}'),
              initialValue: report.inspectorStamp.lowerText,
              decoration: const InputDecoration(labelText: '検査スタンプ下段'),
              onChanged: (value) => report.updateHeader(
                inspectorStamp: report.inspectorStamp.copyWith(
                  lowerText: value,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.dateFormat,
    required this.onChanged,
  });

  final String label;
  final DateTime value;
  final DateFormat dateFormat;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(4),
      onTap: () async {
        final selected = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (selected != null) {
          onChanged(selected);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(dateFormat.format(value)),
      ),
    );
  }
}

class _ResponsiveFields extends StatelessWidget {
  const _ResponsiveFields({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 640) {
          return Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                children[i],
              ],
            ],
          );
        }

        return Row(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(child: children[i]),
            ],
          ],
        );
      },
    );
  }
}
