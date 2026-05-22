import 'package:flutter_test/flutter_test.dart';
import 'package:mtlinspectionsheet/services/ocr_service.dart';

void main() {
  test('parses column-based delivery note OCR text', () {
    const text = '''
工事|(
D16
A
法
10.00
11.00
12.00
*小計*
製
鋼番号
23-1561
23-1200
23-1540
23-1540
本数
74
65]
176
本数合計
741
66
176
質量合計
1,154
1,135
3,291
5,580
''';

    final result = OcrService.parseDeliveryNoteText(text);

    expect(result.lines, hasLength(3));
    expect(result.lines[0].diameter, 'D16');
    expect(result.lines[0].length, 10.00);
    expect(result.lines[0].steelLotNumber, '23-1561');
    expect(result.lines[0].quantity, 74);

    expect(result.lines[1].diameter, 'D16');
    expect(result.lines[1].length, 11.00);
    expect(result.lines[1].steelLotNumber, '23-1200 / 23-1540');
    expect(result.lines[1].quantity, 66);

    expect(result.lines[2].diameter, 'D16');
    expect(result.lines[2].length, 12.00);
    expect(result.lines[2].steelLotNumber, '23-1540');
    expect(result.lines[2].quantity, 176);
  });

  test('uses total quantity rows as candidate count', () {
    const text = '''
D16
11.00
製鋼番号
23-1561
23-1200
23-1540
23-1540
本数合計
74
66
176
質量合計
1,154
1,135
3,291
''';

    final result = OcrService.parseDeliveryNoteText(text);

    expect(result.lines, hasLength(3));
    expect(result.lines[0].diameter, 'D16');
    expect(result.lines[0].length, 10.00);
    expect(result.lines[0].quantity, 74);
    expect(result.lines[0].steelLotNumber, '23-1561');

    expect(result.lines[1].diameter, 'D16');
    expect(result.lines[1].length, 11.00);
    expect(result.lines[1].quantity, 66);
    expect(result.lines[1].steelLotNumber, '23-1200 / 23-1540');

    expect(result.lines[2].diameter, 'D16');
    expect(result.lines[2].length, 12.00);
    expect(result.lines[2].quantity, 176);
    expect(result.lines[2].steelLotNumber, '23-1540');
  });
}
