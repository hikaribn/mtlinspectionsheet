class AppearanceCheck {
  AppearanceCheck({required this.no, this.result = '良'});

  final int no;
  final String result;

  AppearanceCheck copyWith({int? no, String? result}) {
    return AppearanceCheck(no: no ?? this.no, result: result ?? this.result);
  }

  Map<String, dynamic> toJson() {
    return {'no': no, 'result': result};
  }

  factory AppearanceCheck.fromJson(Map<String, dynamic> json) {
    return AppearanceCheck(
      no: (json['no'] as num?)?.toInt() ?? 0,
      result: json['result'] as String? ?? '良',
    );
  }
}
