import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/inspection_report.dart';
import '../models/stamp_info.dart';
import '../widgets/app_nav_bar.dart';
import 'inspection_detail_input_screen.dart';
import 'inspection_item_list_screen.dart';

class ReportOverviewScreen extends StatefulWidget {
  const ReportOverviewScreen({super.key, this.initialReport});

  final InspectionReport? initialReport;

  @override
  State<ReportOverviewScreen> createState() => _ReportOverviewScreenState();
}

class _ReportOverviewScreenState extends State<ReportOverviewScreen> {
  static final _dateFormat = DateFormat('yyyy/MM/dd');

  final _formKey = GlobalKey<FormState>();
  final _materialNameController = TextEditingController(text: '鉄筋');
  final _projectNameController = TextEditingController();
  final _managerUpperController = TextEditingController(text: '課長');
  final _managerCenterController = TextEditingController();
  final _managerLowerController = TextEditingController();
  final _inspectorUpperController = TextEditingController(text: '検査');
  final _inspectorCenterController = TextEditingController();
  final _inspectorLowerController = TextEditingController();

  DateTime _deliveryDate = DateTime.now();
  DateTime _receivingDate = DateTime.now();
  bool _showManagerStamp = true;
  bool _showInspectorStamp = true;

  @override
  void initState() {
    super.initState();
    final report = widget.initialReport;
    if (report != null) {
      _materialNameController.text = report.materialName;
      _projectNameController.text = report.projectName;
      _deliveryDate = report.deliveryDate;
      _receivingDate = report.receivingDate;
      _managerUpperController.text = report.managerStamp.upperText;
      _managerCenterController.text = report.managerStamp.centerText;
      _managerLowerController.text = report.managerStamp.lowerText;
      _inspectorUpperController.text = report.inspectorStamp.upperText;
      _inspectorCenterController.text = report.inspectorStamp.centerText;
      _inspectorLowerController.text = report.inspectorStamp.lowerText;
      _showManagerStamp = report.showManagerStamp;
      _showInspectorStamp = report.showInspectorStamp;
    } else {
      final stampDate = DateFormat('yy.MM.dd').format(DateTime.now());
      _managerCenterController.text = stampDate;
      _inspectorCenterController.text = stampDate;
    }
  }

  @override
  void dispose() {
    _materialNameController.dispose();
    _projectNameController.dispose();
    _managerUpperController.dispose();
    _managerCenterController.dispose();
    _managerLowerController.dispose();
    _inspectorUpperController.dispose();
    _inspectorCenterController.dispose();
    _inspectorLowerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFF4FAFF),
      appBar: AppBar(
        title: const Text(
          '概要入力',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue.shade800,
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
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 168),
              children: [
                _SectionCard(
                  title: '基本情報',
                  icon: Icons.assignment_rounded,
                  children: [
                    _RoundedTextField(
                      controller: _materialNameController,
                      labelText: '材料名',
                    ),
                    const SizedBox(height: 14),
                    _RoundedTextField(
                      controller: _projectNameController,
                      labelText: '物件名',
                    ),
                    const SizedBox(height: 14),
                    _DatePickerField(
                      labelText: '納品日',
                      value: _deliveryDate,
                      dateFormat: _dateFormat,
                      onChanged: (value) {
                        setState(() => _deliveryDate = value);
                      },
                    ),
                    const SizedBox(height: 14),
                    _DatePickerField(
                      labelText: '納入日',
                      value: _receivingDate,
                      dateFormat: _dateFormat,
                      onChanged: (value) {
                        setState(() => _receivingDate = value);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _SectionCard(
                  title: '課長スタンプ',
                  icon: Icons.verified_rounded,
                  children: [
                    _StampVisibilityCheckbox(
                      title: 'PDFに課長スタンプを表示',
                      value: _showManagerStamp,
                      onChanged: (value) {
                        setState(() => _showManagerStamp = value ?? true);
                      },
                    ),
                    const SizedBox(height: 14),
                    _RoundedTextField(
                      controller: _managerUpperController,
                      labelText: '上段文字',
                    ),
                    const SizedBox(height: 14),
                    _RoundedTextField(
                      controller: _managerCenterController,
                      labelText: '中央日付',
                    ),
                    const SizedBox(height: 14),
                    _RoundedTextField(
                      controller: _managerLowerController,
                      labelText: '下段文字',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _SectionCard(
                  title: '検査スタンプ',
                  icon: Icons.fact_check_rounded,
                  children: [
                    _StampVisibilityCheckbox(
                      title: 'PDFに検査スタンプを表示',
                      value: _showInspectorStamp,
                      onChanged: (value) {
                        setState(() => _showInspectorStamp = value ?? true);
                      },
                    ),
                    const SizedBox(height: 14),
                    _RoundedTextField(
                      controller: _inspectorUpperController,
                      labelText: '上段文字',
                    ),
                    const SizedBox(height: 14),
                    _RoundedTextField(
                      controller: _inspectorCenterController,
                      labelText: '中央日付',
                    ),
                    const SizedBox(height: 14),
                    _RoundedTextField(
                      controller: _inspectorLowerController,
                      labelText: '下段文字',
                    ),
                  ],
                ),
              ],
            ),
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
                child: FilledButton(
                  onPressed: _goToDetailInput,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1264C8),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  child: const Text('明細入力へ進む'),
                ),
              ),
            ),
            AppNavBar(
              currentIndex: 1,
              onHomeTap: _goHome,
              onOverviewTap: () {},
              onDetailTap: _goToDetailInput,
              onListTap: _goToList,
            ),
          ],
        ),
      ),
    );
  }

  InspectionReport? _validatedReport() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return null;
    }

    final now = DateTime.now();
    final existingReport = widget.initialReport;
    return InspectionReport(
      id: existingReport?.id ?? now.millisecondsSinceEpoch.toString(),
      materialName: _materialNameController.text.trim().isEmpty
          ? '鉄筋'
          : _materialNameController.text.trim(),
      projectName: _projectNameController.text.trim(),
      deliveryDate: _deliveryDate,
      receivingDate: _receivingDate,
      managerStamp: StampInfo(
        title: '課長',
        upperText: _managerUpperController.text.trim(),
        centerText: _managerCenterController.text.trim(),
        lowerText: _managerLowerController.text.trim(),
      ),
      inspectorStamp: StampInfo(
        title: '検査',
        upperText: _inspectorUpperController.text.trim(),
        centerText: _inspectorCenterController.text.trim(),
        lowerText: _inspectorLowerController.text.trim(),
      ),
      showManagerStamp: _showManagerStamp,
      showInspectorStamp: _showInspectorStamp,
      items:
          existingReport?.items.map((item) => item.copy()).toList() ?? const [],
      note: existingReport?.note ?? '',
      createdAt: existingReport?.createdAt ?? now,
      updatedAt: now,
    );
  }

  void _goToDetailInput() {
    final report = _validatedReport();
    if (report == null) {
      return;
    }

    context.read<InspectionReport>().replaceWith(report);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InspectionDetailInputScreen(report: report),
      ),
    );
  }

  void _goToList() {
    final report = _validatedReport();
    if (report == null) {
      return;
    }

    context.read<InspectionReport>().replaceWith(report);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InspectionItemListScreen(report: report),
      ),
    );
  }

  void _goHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}

class _StampVisibilityCheckbox extends StatelessWidget {
  const _StampVisibilityCheckbox({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FBFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCEBFA)),
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: onChanged,
        title: Text(title),
        activeColor: const Color(0xFF1264C8),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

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
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFF071A33),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _RoundedTextField extends StatelessWidget {
  const _RoundedTextField({required this.controller, required this.labelText});

  final TextEditingController controller;
  final String labelText;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: _inputDecoration(labelText),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  const _DatePickerField({
    required this.labelText,
    required this.value,
    required this.dateFormat,
    required this.onChanged,
  });

  final String labelText;
  final DateTime value;
  final DateFormat dateFormat;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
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
        decoration: _inputDecoration(labelText),
        child: Row(
          children: [
            Expanded(child: Text(dateFormat.format(value))),
            const Icon(Icons.calendar_month_rounded, color: Color(0xFF1264C8)),
          ],
        ),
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
  );
}
