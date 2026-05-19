class DeliveryNoteOcrResult {
  DeliveryNoteOcrResult({
    this.deliveryDate,
    required this.rawText,
    List<DeliveryNoteOcrLine>? lines,
  }) : lines = lines ?? [];

  final DateTime? deliveryDate;
  final String rawText;
  final List<DeliveryNoteOcrLine> lines;
}

class DeliveryNoteOcrLine {
  DeliveryNoteOcrLine({
    this.steelType = '',
    this.diameter = '',
    this.length,
    this.quantity,
    this.steelLotNumber = '',
    this.remarks = '',
  });

  final String steelType;
  final String diameter;
  final double? length;
  final int? quantity;
  final String steelLotNumber;
  final String remarks;

  DeliveryNoteOcrLine copyWith({
    String? steelType,
    String? diameter,
    double? length,
    int? quantity,
    String? steelLotNumber,
    String? remarks,
  }) {
    return DeliveryNoteOcrLine(
      steelType: steelType ?? this.steelType,
      diameter: diameter ?? this.diameter,
      length: length ?? this.length,
      quantity: quantity ?? this.quantity,
      steelLotNumber: steelLotNumber ?? this.steelLotNumber,
      remarks: remarks ?? this.remarks,
    );
  }
}
