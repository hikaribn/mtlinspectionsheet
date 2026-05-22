import 'package:flutter/material.dart';

import '../models/appearance_check.dart';
import '../models/inspection_item.dart';

class InspectionItemEditScreen extends StatefulWidget {
  const InspectionItemEditScreen({
    super.key,
    required this.item,
    required this.index,
  });

  final InspectionItem item;
  final int index;

  @override
  State<InspectionItemEditScreen> createState() =>
      _InspectionItemEditScreenState();
}

class _InspectionItemEditScreenState extends State<InspectionItemEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _steelTypeController;
  late final TextEditingController _diameterController;
  late final TextEditingController _lengthController;
  late final TextEditingController _quantityController;
  late final TextEditingController _steelLotNumberController;
  late final TextEditingController _remarksController;

  late List<String> _appearanceResults;
  late bool _deliveryNoteChecked;
  late bool _jisMarkChecked;
  late bool _millSheetChecked;
  late String _judgment;

  bool get _hasFailedAppearance => _appearanceResults.contains('否');

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _steelTypeController = TextEditingController(text: item.steelType);
    _diameterController = TextEditingController(text: item.diameter);
    _lengthController = TextEditingController(
      text: item.length == 0 ? '' : item.length.toStringAsFixed(2),
    );
    _quantityController = TextEditingController(
      text: item.quantity == 0 ? '' : item.quantity.toString(),
    );
    _steelLotNumberController = TextEditingController(
      text: item.steelLotNumber,
    );
    _remarksController = TextEditingController(text: item.remarks);
    _appearanceResults = List.generate(
      5,
      (index) => index < item.appearanceChecks.length
          ? item.appearanceChecks[index].result
          : '良',
    );
    _deliveryNoteChecked = item.deliveryNoteChecked;
    _jisMarkChecked = item.jisMarkChecked;
    _millSheetChecked = item.millSheetChecked;
    _judgment = item.judgment;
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
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFF4FAFF),
      appBar: AppBar(
        title: const Text('明細編集'),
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
                          minLines: 2,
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
        minimum: const EdgeInsets.fromLTRB(18, 10, 18, 16),
        child: SizedBox(
          height: 56,
          child: FilledButton(
            onPressed: _save,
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
            child: const Text('保存'),
          ),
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

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final updatedItem = widget.item.copyWith(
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

    Navigator.of(context).pop(updatedItem);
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
