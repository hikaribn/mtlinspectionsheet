import 'appearance_check.dart';

class InspectionItem {
  InspectionItem({
    String? id,
    this.itemNo = 1,
    this.steelType = '',
    this.diameter = '',
    this.length = 0,
    this.quantity = 0,
    this.sampleCount = 5,
    List<AppearanceCheck>? appearanceChecks,
    this.deliveryNoteChecked = true,
    this.jisMarkChecked = true,
    this.millSheetChecked = true,
    this.steelLotNumber = '',
    this.judgment = '合格',
    this.remarks = '',
  }) : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
       appearanceChecks = appearanceChecks ?? defaultAppearanceChecks();

  final String id;
  final int itemNo;
  final String steelType;
  final String diameter;
  final double length;
  final int quantity;
  final int sampleCount;
  final List<AppearanceCheck> appearanceChecks;
  final bool deliveryNoteChecked;
  final bool jisMarkChecked;
  final bool millSheetChecked;
  final String steelLotNumber;
  final String judgment;
  final String remarks;

  static List<AppearanceCheck> defaultAppearanceChecks([int count = 5]) {
    return List.generate(count, (index) => AppearanceCheck(no: index + 1));
  }

  InspectionItem copy() => copyWith();

  InspectionItem copyWith({
    String? id,
    int? itemNo,
    String? steelType,
    String? diameter,
    double? length,
    int? quantity,
    int? sampleCount,
    List<AppearanceCheck>? appearanceChecks,
    bool? deliveryNoteChecked,
    bool? jisMarkChecked,
    bool? millSheetChecked,
    String? steelLotNumber,
    String? judgment,
    String? remarks,
  }) {
    return InspectionItem(
      id: id ?? this.id,
      itemNo: itemNo ?? this.itemNo,
      steelType: steelType ?? this.steelType,
      diameter: diameter ?? this.diameter,
      length: length ?? this.length,
      quantity: quantity ?? this.quantity,
      sampleCount: sampleCount ?? this.sampleCount,
      appearanceChecks:
          appearanceChecks ??
          this.appearanceChecks.map((check) => check.copyWith()).toList(),
      deliveryNoteChecked: deliveryNoteChecked ?? this.deliveryNoteChecked,
      jisMarkChecked: jisMarkChecked ?? this.jisMarkChecked,
      millSheetChecked: millSheetChecked ?? this.millSheetChecked,
      steelLotNumber: steelLotNumber ?? this.steelLotNumber,
      judgment: judgment ?? this.judgment,
      remarks: remarks ?? this.remarks,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'itemNo': itemNo,
      'steelType': steelType,
      'diameter': diameter,
      'length': length,
      'quantity': quantity,
      'sampleCount': sampleCount,
      'appearanceChecks': appearanceChecks
          .map((check) => check.toJson())
          .toList(),
      'deliveryNoteChecked': deliveryNoteChecked,
      'jisMarkChecked': jisMarkChecked,
      'millSheetChecked': millSheetChecked,
      'steelLotNumber': steelLotNumber,
      'judgment': judgment,
      'remarks': remarks,
    };
  }

  factory InspectionItem.fromJson(Map<String, dynamic> json) {
    final sampleCount = (json['sampleCount'] as num?)?.toInt() ?? 5;
    final checksJson = json['appearanceChecks'] as List<dynamic>?;

    return InspectionItem(
      id:
          json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      itemNo: (json['itemNo'] as num?)?.toInt() ?? 1,
      steelType: json['steelType'] as String? ?? '',
      diameter: json['diameter'] as String? ?? '',
      length: (json['length'] as num?)?.toDouble() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      sampleCount: sampleCount,
      appearanceChecks:
          checksJson
              ?.whereType<Map<String, dynamic>>()
              .map(AppearanceCheck.fromJson)
              .toList() ??
          defaultAppearanceChecks(sampleCount),
      deliveryNoteChecked: json['deliveryNoteChecked'] as bool? ?? true,
      jisMarkChecked: json['jisMarkChecked'] as bool? ?? true,
      millSheetChecked: json['millSheetChecked'] as bool? ?? true,
      steelLotNumber: json['steelLotNumber'] as String? ?? '',
      judgment: json['judgment'] as String? ?? '合格',
      remarks: json['remarks'] as String? ?? '',
    );
  }
}
