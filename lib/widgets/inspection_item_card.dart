import 'package:flutter/material.dart';

import '../models/inspection_item.dart';

class InspectionItemCard extends StatefulWidget {
  const InspectionItemCard({
    super.key,
    required this.index,
    required this.resetToken,
    required this.item,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
  });

  final int index;
  final int resetToken;
  final InspectionItem item;
  final bool canRemove;
  final ValueChanged<InspectionItem> onChanged;
  final VoidCallback onRemove;

  @override
  State<InspectionItemCard> createState() => _InspectionItemCardState();
}

class _InspectionItemCardState extends State<InspectionItemCard> {
  late InspectionItem _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.item.copy();
  }

  @override
  void didUpdateWidget(covariant InspectionItemCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetToken != widget.resetToken ||
        oldWidget.index != widget.index) {
      _draft = widget.item.copy();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '明細 ${widget.index + 1}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: '明細削除',
                  onPressed: widget.canRemove ? widget.onRemove : null,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _FieldGrid(
              children: [
                TextFormField(
                  key: ValueKey(
                    'steelType-${widget.resetToken}-${widget.index}',
                  ),
                  initialValue: _draft.steelType,
                  decoration: const InputDecoration(labelText: '鋼種'),
                  onChanged: (value) => _emit(steelType: value),
                ),
                TextFormField(
                  key: ValueKey(
                    'diameter-${widget.resetToken}-${widget.index}',
                  ),
                  initialValue: _draft.diameter,
                  decoration: const InputDecoration(labelText: '鉄筋径'),
                  onChanged: (value) => _emit(diameter: value),
                ),
                TextFormField(
                  key: ValueKey('length-${widget.resetToken}-${widget.index}'),
                  initialValue: _draft.length == 0
                      ? ''
                      : _draft.length.toStringAsFixed(2),
                  decoration: const InputDecoration(labelText: '長さ'),
                  keyboardType: TextInputType.number,
                  onChanged: (value) =>
                      _emit(length: double.tryParse(value) ?? 0),
                ),
                TextFormField(
                  key: ValueKey(
                    'quantity-${widget.resetToken}-${widget.index}',
                  ),
                  initialValue: _draft.quantity == 0
                      ? ''
                      : _draft.quantity.toString(),
                  decoration: const InputDecoration(labelText: '納入数量'),
                  keyboardType: TextInputType.number,
                  onChanged: (value) =>
                      _emit(quantity: int.tryParse(value) ?? 0),
                ),
                TextFormField(
                  key: ValueKey(
                    'steelLotNumber-${widget.resetToken}-${widget.index}',
                  ),
                  initialValue: _draft.steelLotNumber,
                  decoration: const InputDecoration(labelText: '製鋼番号'),
                  onChanged: (value) => _emit(steelLotNumber: value),
                ),
                DropdownButtonFormField<String>(
                  initialValue: _draft.judgment,
                  decoration: const InputDecoration(labelText: '判定'),
                  items: const [
                    DropdownMenuItem(value: '合格', child: Text('合格')),
                    DropdownMenuItem(value: '不合格', child: Text('不合格')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      _emit(judgment: value);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                FilterChip(
                  label: const Text('納品書確認'),
                  selected: _draft.deliveryNoteChecked,
                  onSelected: (value) => _emit(deliveryNoteChecked: value),
                ),
                FilterChip(
                  label: const Text('JISマーク確認'),
                  selected: _draft.jisMarkChecked,
                  onSelected: (value) => _emit(jisMarkChecked: value),
                ),
                FilterChip(
                  label: const Text('材料検査証明書確認'),
                  selected: _draft.millSheetChecked,
                  onSelected: (value) => _emit(millSheetChecked: value),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: ValueKey('remarks-${widget.resetToken}-${widget.index}'),
              initialValue: _draft.remarks,
              decoration: const InputDecoration(labelText: '備考'),
              onChanged: (value) => _emit(remarks: value),
            ),
          ],
        ),
      ),
    );
  }

  void _emit({
    String? steelType,
    String? diameter,
    double? length,
    int? quantity,
    bool? deliveryNoteChecked,
    bool? jisMarkChecked,
    bool? millSheetChecked,
    String? steelLotNumber,
    String? judgment,
    String? remarks,
  }) {
    _draft = _draft.copyWith(
      steelType: steelType,
      diameter: diameter,
      length: length,
      quantity: quantity,
      deliveryNoteChecked: deliveryNoteChecked,
      jisMarkChecked: jisMarkChecked,
      millSheetChecked: millSheetChecked,
      steelLotNumber: steelLotNumber,
      judgment: judgment,
      remarks: remarks,
    );
    widget.onChanged(_draft.copy());
    setState(() {});
  }
}

class _FieldGrid extends StatelessWidget {
  const _FieldGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 3
            : constraints.maxWidth >= 600
            ? 2
            : 1;
        final rows = <Widget>[];

        for (var i = 0; i < children.length; i += columns) {
          rows.add(
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
              child: Row(
                children: [
                  for (var j = 0; j < columns; j++) ...[
                    if (j > 0) const SizedBox(width: 12),
                    Expanded(
                      child: i + j < children.length
                          ? children[i + j]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
        }

        return Column(children: rows);
      },
    );
  }
}
