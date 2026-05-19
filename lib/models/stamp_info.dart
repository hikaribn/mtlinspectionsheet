class StampInfo {
  StampInfo({
    required this.title,
    this.upperText = '',
    this.centerText = '',
    this.lowerText = '',
  });

  final String title;
  final String upperText;
  final String centerText;
  final String lowerText;

  StampInfo copyWith({
    String? title,
    String? upperText,
    String? centerText,
    String? lowerText,
  }) {
    return StampInfo(
      title: title ?? this.title,
      upperText: upperText ?? this.upperText,
      centerText: centerText ?? this.centerText,
      lowerText: lowerText ?? this.lowerText,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'upperText': upperText,
      'centerText': centerText,
      'lowerText': lowerText,
    };
  }

  factory StampInfo.fromJson(Map<String, dynamic> json) {
    return StampInfo(
      title: json['title'] as String? ?? '',
      upperText: json['upperText'] as String? ?? '',
      centerText: json['centerText'] as String? ?? '',
      lowerText: json['lowerText'] as String? ?? '',
    );
  }
}
