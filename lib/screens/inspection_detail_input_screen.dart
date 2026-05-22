import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/appearance_check.dart';
import '../models/inspection_item.dart';
import '../models/inspection_report.dart';
import '../widgets/app_nav_bar.dart';
import 'delivery_note_ocr_screen.dart';
import 'inspection_item_list_screen.dart';
import 'report_overview_screen.dart';

class InspectionDetailInputScreen extends StatefulWidget {
  const InspectionDetailInputScreen({super.key, required this.report});

  final InspectionReport report;

  @override
  State<InspectionDetailInputScreen> createState() =>
      _InspectionDetailInputScreenState();
}

class _InspectionDetailInputScreenState
    extends State<InspectionDetailInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _steelTypeController = TextEditingController();
  final _diameterController = TextEditingController();
  final _lengthController = TextEditingController();
  final _quantityController = TextEditingController();
  final _steelLotNumberController = TextEditingController();
  final _remarksController = TextEditingController();

  List<String> _appearanceResults = List.filled(5, '良');
  bool _deliveryNoteChecked = false;
  bool _jisMarkChecked = false;
  bool _millSheetChecked = false;
  String _judgment = '合格';

  bool get _hasFailedAppearance => _appearanceResults.contains('否');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<InspectionReport>().replaceWith(widget.report);
    });
  }

  @override
  void dispose() {
    _steelTypeController.dispose();
    _diameterController.dispose();
    _lengthController.dispose();
    _quantityController.dispose();
    _steelLotNumberController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final report = context.watch<InspectionReport>();

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFF4FAFF),
      appBar: AppBar(
        title: const Text(
          '検査明細入力',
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
                _ItemCountHeader(count: report.items.length),
                const SizedBox(height: 16),
                _OcrLaunchButton(onPressed: _openOcrScreen),
                const SizedBox(height: 16),
                _SectionCard(
                  title: '基本項目',
                  icon: Icons.straighten_rounded,
                  children: [
                    _WeightedFieldRow(
                      flexes: const [1, 1, 1],
                      children: [
                        _RoundedTextField(
                          controller: _steelTypeController,
                          labelText: '種別',
                          hintText: 'SD295',
                          validator: _requiredValidator,
                        ),
                        _RoundedTextField(
                          controller: _diameterController,
                          labelText: '鉄筋径',
                          hintText: 'D16',
                          validator: _requiredValidator,
                        ),
                        _RoundedTextField(
                          controller: _lengthController,
                          labelText: '長さ',
                          hintText: '10.00',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: _doubleValidator,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _WeightedFieldRow(
                      flexes: const [1, 2],
                      children: [
                        _RoundedTextField(
                          controller: _quantityController,
                          labelText: '納入数量',
                          hintText: '74',
                          keyboardType: TextInputType.number,
                          validator: _intValidator,
                        ),
                        _RoundedTextField(
                          controller: _steelLotNumberController,
                          labelText: '製鋼番号',
                          hintText: '23-1561\n23-1540',
                          keyboardType: TextInputType.multiline,
                          minLines: 1,
                          maxLines: 4,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _WeightedFieldRow(
                  flexes: const [1, 1],
                  children: [
                    _SectionCard(
                      title: '外見検査',
                      icon: Icons.visibility_rounded,
                      children: [
                        for (
                          var index = 0;
                          index < _appearanceResults.length;
                          index++
                        ) ...[
                          _AppearanceDropdown(
                            no: index + 1,
                            value: _appearanceResults[index],
                            onChanged: (value) =>
                                _updateAppearanceResult(index, value),
                          ),
                          if (index < _appearanceResults.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    ),
                    _SectionCard(
                      title: '書類確認',
                      icon: Icons.task_alt_rounded,
                      children: [
                        _RoundedCheckboxTile(
                          title: '納品書確認',
                          value: _deliveryNoteChecked,
                          onChanged: (value) {
                            setState(
                              () => _deliveryNoteChecked = value ?? true,
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        _RoundedCheckboxTile(
                          title: 'JISマーク確認',
                          value: _jisMarkChecked,
                          onChanged: (value) {
                            setState(() => _jisMarkChecked = value ?? true);
                          },
                        ),
                        const SizedBox(height: 10),
                        _RoundedCheckboxTile(
                          title: '材料検査証明書確認',
                          value: _millSheetChecked,
                          onChanged: (value) {
                            setState(() => _millSheetChecked = value ?? true);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _SectionCard(
                  title: '判定・備考',
                  icon: Icons.fact_check_rounded,
                  children: [
                    DropdownButtonFormField<String>(
                      key: ValueKey('judgment-$_judgment'),
                      initialValue: _judgment,
                      decoration: _inputDecoration('判定'),
                      items: const [
                        DropdownMenuItem(value: '合格', child: Text('合格')),
                        DropdownMenuItem(value: '不合格', child: Text('不合格')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _judgment = _hasFailedAppearance ? '不合格' : value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _remarksController,
                      minLines: 3,
                      maxLines: 5,
                      decoration: _inputDecoration('備考'),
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
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: FilledButton(
                        onPressed: _addItem,
                        style: _buttonStyle(const Color(0xFF1264C8)),
                        child: const Text('明細を追加'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: FilledButton(
                        onPressed: _goToList,
                        style: _buttonStyle(const Color(0xFF0F766E)),
                        child: const Text('一覧へ進む'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AppNavBar(
              currentIndex: 2,
              onHomeTap: _goHome,
              onOverviewTap: _openOverview,
              onDetailTap: () {},
              onListTap: _goToList,
            ),
          ],
        ),
      ),
    );
  }

  void _goHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _openOverview() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReportOverviewScreen(
          initialReport: context.read<InspectionReport>().copy(),
        ),
      ),
    );
  }

  void _openOcrScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DeliveryNoteOcrScreen(
          report: context.read<InspectionReport>().copy(),
        ),
      ),
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '必須項目です';
    }
    return null;
  }

  String? _doubleValidator(String? value) {
    final requiredError = _requiredValidator(value);
    if (requiredError != null) {
      return requiredError;
    }
    if (double.tryParse(value!.trim()) == null) {
      return '数値で入力してください';
    }
    return null;
  }

  String? _intValidator(String? value) {
    final requiredError = _requiredValidator(value);
    if (requiredError != null) {
      return requiredError;
    }
    if (int.tryParse(value!.trim()) == null) {
      return '整数で入力してください';
    }
    return null;
  }

  void _updateAppearanceResult(int index, String? value) {
    if (value == null) {
      return;
    }

    setState(() {
      _appearanceResults[index] = value;
      _judgment = _appearanceResults.contains('否') ? '不合格' : '合格';
    });
  }

  void _addItem() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final report = context.read<InspectionReport>();
    final item = InspectionItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      itemNo: report.items.length + 1,
      steelType: _steelTypeController.text.trim(),
      diameter: _diameterController.text.trim(),
      length: double.parse(_lengthController.text.trim()),
      quantity: int.parse(_quantityController.text.trim()),
      sampleCount: 5,
      appearanceChecks: [
        for (var i = 0; i < _appearanceResults.length; i++)
          AppearanceCheck(no: i + 1, result: _appearanceResults[i]),
      ],
      deliveryNoteChecked: _deliveryNoteChecked,
      jisMarkChecked: _jisMarkChecked,
      millSheetChecked: _millSheetChecked,
      steelLotNumber: _steelLotNumberController.text.trim(),
      judgment: _judgment,
      remarks: _remarksController.text.trim(),
    );

    report.addInspectionItem(item);
    _resetForm();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('明細を追加しました')));
  }

  void _resetForm() {
    final currentSteelType = _steelTypeController.text;
    final currentRemarks = _remarksController.text;

    _formKey.currentState?.reset();
    _steelTypeController.text = currentSteelType;
    _remarksController.text = currentRemarks;
    _diameterController.clear();
    _lengthController.clear();
    _quantityController.clear();
    _steelLotNumberController.clear();
    setState(() {
      _appearanceResults = List.filled(5, '良');
      _deliveryNoteChecked = true;
      _jisMarkChecked = true;
      _millSheetChecked = true;
      _judgment = '合格';
    });
  }

  void _goToList() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InspectionItemListScreen(
          report: context.read<InspectionReport>().copy(),
        ),
      ),
    );
  }

  ButtonStyle _buttonStyle(Color color) {
    return FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
    );
  }
}

class _WeightedFieldRow extends StatelessWidget {
  const _WeightedFieldRow({required this.flexes, required this.children});

  final List<int> flexes;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    assert(flexes.length == children.length);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < children.length; index++) ...[
          if (index > 0) const SizedBox(width: 12),
          Expanded(flex: flexes[index], child: children[index]),
        ],
      ],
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
        label: const Text('納品書をOCRで読み取る'),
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

class _ItemCountHeader extends StatelessWidget {
  const _ItemCountHeader({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFE7F2FF),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.playlist_add_check_rounded,
            color: Color(0xFF1264C8),
          ),
          const SizedBox(width: 10),
          Text(
            '追加済み明細：$count件',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: const Color(0xFF071A33),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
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
  const _RoundedTextField({
    required this.controller,
    required this.labelText,
    this.hintText,
    this.keyboardType,
    this.minLines = 1,
    this.maxLines = 1,
    this.validator,
  });

  final TextEditingController controller;
  final String labelText;
  final String? hintText;
  final TextInputType? keyboardType;
  final int minLines;
  final int maxLines;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      validator: validator,
      decoration: _inputDecoration(labelText).copyWith(hintText: hintText),
    );
  }
}

class _AppearanceDropdown extends StatelessWidget {
  const _AppearanceDropdown({
    required this.no,
    required this.value,
    required this.onChanged,
  });

  final int no;
  final String value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      key: ValueKey('appearance-$no-$value'),
      initialValue: value,
      decoration: _inputDecoration('No.$no'),
      items: const [
        DropdownMenuItem(value: '良', child: Text('良')),
        DropdownMenuItem(value: '否', child: Text('否')),
      ],
      onChanged: onChanged,
    );
  }
}

class _RoundedCheckboxTile extends StatelessWidget {
  const _RoundedCheckboxTile({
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
