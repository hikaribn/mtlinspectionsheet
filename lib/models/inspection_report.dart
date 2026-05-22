import 'package:flutter/foundation.dart';

import 'inspection_item.dart';
import 'stamp_info.dart';

class InspectionReport extends ChangeNotifier {
  InspectionReport({
    String? id,
    this.materialName = '鉄筋',
    this.projectName = '',
    DateTime? deliveryDate,
    DateTime? receivingDate,
    StampInfo? managerStamp,
    StampInfo? inspectorStamp,
    this.showManagerStamp = true,
    this.showInspectorStamp = true,
    List<InspectionItem>? items,
    this.note = '',
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
       deliveryDate = deliveryDate ?? DateTime.now(),
       receivingDate = receivingDate ?? DateTime.now(),
       managerStamp = managerStamp ?? StampInfo(title: '課長'),
       inspectorStamp = inspectorStamp ?? StampInfo(title: '検査'),
       items = items ?? [InspectionItem()],
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  String id;
  String materialName;
  String projectName;
  DateTime deliveryDate;
  DateTime receivingDate;
  StampInfo managerStamp;
  StampInfo inspectorStamp;
  bool showManagerStamp;
  bool showInspectorStamp;
  List<InspectionItem> items;
  String note;
  DateTime createdAt;
  DateTime updatedAt;

  int formRevision = 0;

  void updateHeader({
    String? materialName,
    String? projectName,
    DateTime? deliveryDate,
    DateTime? receivingDate,
    StampInfo? managerStamp,
    StampInfo? inspectorStamp,
    bool? showManagerStamp,
    bool? showInspectorStamp,
    String? note,
    bool notify = false,
  }) {
    this.materialName = materialName ?? this.materialName;
    this.projectName = projectName ?? this.projectName;
    this.deliveryDate = deliveryDate ?? this.deliveryDate;
    this.receivingDate = receivingDate ?? this.receivingDate;
    this.managerStamp = managerStamp ?? this.managerStamp;
    this.inspectorStamp = inspectorStamp ?? this.inspectorStamp;
    this.showManagerStamp = showManagerStamp ?? this.showManagerStamp;
    this.showInspectorStamp = showInspectorStamp ?? this.showInspectorStamp;
    this.note = note ?? this.note;
    _touch();
    if (notify) {
      notifyListeners();
    }
  }

  void updateItem(int index, InspectionItem item, {bool notify = false}) {
    if (index < 0 || index >= items.length) {
      return;
    }
    items[index] = item.copyWith(itemNo: index + 1);
    _touch();
    if (notify) {
      notifyListeners();
    }
  }

  void addItem() {
    items.add(InspectionItem(itemNo: items.length + 1));
    _touch();
    notifyListeners();
  }

  void addInspectionItem(InspectionItem item) {
    items.add(item.copyWith(itemNo: items.length + 1));
    _touch();
    notifyListeners();
  }

  void removeItem(int index) {
    if (items.length == 1 || index < 0 || index >= items.length) {
      return;
    }
    items.removeAt(index);
    items = _renumberItems(items);
    _touch();
    notifyListeners();
  }

  void removeInspectionItem(int index) {
    if (index < 0 || index >= items.length) {
      return;
    }
    items.removeAt(index);
    items = _renumberItems(items);
    _touch();
    notifyListeners();
  }

  void clear() {
    materialName = '鉄筋';
    projectName = '';
    deliveryDate = DateTime.now();
    receivingDate = DateTime.now();
    managerStamp = StampInfo(title: '課長');
    inspectorStamp = StampInfo(title: '検査');
    showManagerStamp = true;
    showInspectorStamp = true;
    note = '';
    updatedAt = DateTime.now();
    formRevision++;
    items = [InspectionItem()];
    notifyListeners();
  }

  void replaceWith(InspectionReport report) {
    id = report.id;
    materialName = report.materialName;
    projectName = report.projectName;
    deliveryDate = report.deliveryDate;
    receivingDate = report.receivingDate;
    managerStamp = report.managerStamp.copyWith();
    inspectorStamp = report.inspectorStamp.copyWith();
    showManagerStamp = report.showManagerStamp;
    showInspectorStamp = report.showInspectorStamp;
    items = report.items.map((item) => item.copy()).toList();
    note = report.note;
    createdAt = report.createdAt;
    updatedAt = report.updatedAt;
    formRevision++;
    notifyListeners();
  }

  InspectionReport copyWith({
    String? id,
    String? materialName,
    String? projectName,
    DateTime? deliveryDate,
    DateTime? receivingDate,
    StampInfo? managerStamp,
    StampInfo? inspectorStamp,
    bool? showManagerStamp,
    bool? showInspectorStamp,
    List<InspectionItem>? items,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return InspectionReport(
      id: id ?? this.id,
      materialName: materialName ?? this.materialName,
      projectName: projectName ?? this.projectName,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      receivingDate: receivingDate ?? this.receivingDate,
      managerStamp: managerStamp ?? this.managerStamp.copyWith(),
      inspectorStamp: inspectorStamp ?? this.inspectorStamp.copyWith(),
      showManagerStamp: showManagerStamp ?? this.showManagerStamp,
      showInspectorStamp: showInspectorStamp ?? this.showInspectorStamp,
      items: items ?? this.items.map((item) => item.copy()).toList(),
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    )..formRevision = formRevision;
  }

  InspectionReport copy() => copyWith();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'materialName': materialName,
      'projectName': projectName,
      'deliveryDate': deliveryDate.toIso8601String(),
      'receivingDate': receivingDate.toIso8601String(),
      'managerStamp': managerStamp.toJson(),
      'inspectorStamp': inspectorStamp.toJson(),
      'showManagerStamp': showManagerStamp,
      'showInspectorStamp': showInspectorStamp,
      'items': items.map((item) => item.toJson()).toList(),
      'note': note,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory InspectionReport.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List<dynamic>?;

    return InspectionReport(
      id:
          json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      materialName: json['materialName'] as String? ?? '鉄筋',
      projectName: json['projectName'] as String? ?? '',
      deliveryDate: _parseDate(json['deliveryDate']),
      receivingDate: _parseDate(json['receivingDate']),
      managerStamp: _stampFromJson(json['managerStamp'], '課長'),
      inspectorStamp: _stampFromJson(json['inspectorStamp'], '検査'),
      showManagerStamp: json['showManagerStamp'] as bool? ?? true,
      showInspectorStamp: json['showInspectorStamp'] as bool? ?? true,
      items:
          itemsJson
              ?.whereType<Map<String, dynamic>>()
              .map(InspectionItem.fromJson)
              .toList() ??
          [InspectionItem()],
      note: json['note'] as String? ?? '',
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  static InspectionReport sample() {
    final now = DateTime.now();
    return InspectionReport(
      id: 'sample-report-001',
      materialName: '鉄筋',
      projectName: 'サンプル物件',
      deliveryDate: now,
      receivingDate: now,
      managerStamp: StampInfo(
        title: '課長',
        upperText: '確認',
        centerText: '${now.month}/${now.day}',
        lowerText: '課長',
      ),
      inspectorStamp: StampInfo(
        title: '検査',
        upperText: '受入',
        centerText: '${now.month}/${now.day}',
        lowerText: '検査',
      ),
      items: [
        InspectionItem(
          id: 'sample-item-001',
          itemNo: 1,
          steelType: 'SD295',
          diameter: 'D16',
          length: 10,
          quantity: 120,
          steelLotNumber: 'LOT-001',
        ),
      ],
      note: 'サンプルデータ',
      createdAt: now,
      updatedAt: now,
    );
  }

  static DateTime _parseDate(Object? value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }

  static StampInfo _stampFromJson(Object? value, String defaultTitle) {
    if (value is Map<String, dynamic>) {
      return StampInfo.fromJson(value);
    }
    return StampInfo(title: defaultTitle);
  }

  static List<InspectionItem> _renumberItems(List<InspectionItem> items) {
    return items
        .asMap()
        .entries
        .map((entry) => entry.value.copyWith(itemNo: entry.key + 1))
        .toList();
  }

  void _touch() {
    updatedAt = DateTime.now();
  }
}

InspectionReport createSampleInspectionReport() {
  return InspectionReport.sample();
}
