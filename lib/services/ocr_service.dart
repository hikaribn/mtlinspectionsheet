import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../models/delivery_note_ocr_result.dart';

class OcrService {
  static Future<String> recognizeTextFromImage(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final recognizer = TextRecognizer(script: TextRecognitionScript.japanese);

    try {
      final recognizedText = await recognizer.processImage(inputImage);
      return recognizedText.text;
    } finally {
      await recognizer.close();
    }
  }

  static DeliveryNoteOcrResult parseDeliveryNoteText(String text) {
    final deliveryDate = _parseDate(text);
    final lines = <DeliveryNoteOcrLine>[];
    String lastSteelType = '';
    String lastDiameter = '';

    for (final rawLine in text.split(RegExp(r'\r?\n'))) {
      final line = _normalizeLine(rawLine);
      if (line.isEmpty) {
        continue;
      }

      final steelType = _firstMatch(
        line,
        RegExp(r'\bSD\s*\d{3}\b', caseSensitive: false),
      ).replaceAll(' ', '').toUpperCase();
      if (steelType.isNotEmpty) {
        lastSteelType = steelType;
      }

      final diameter = _firstMatch(
        line,
        RegExp(r'\bD\s*\d{2}\b', caseSensitive: false),
      ).replaceAll(' ', '').toUpperCase();
      if (diameter.isNotEmpty) {
        lastDiameter = diameter;
      }

      final length = _parseLength(line, diameterFound: diameter.isNotEmpty);
      final lotNumber = _firstMatch(
        line,
        RegExp(r'\b\d{2,4}[-ー−]\d{2,5}\b'),
      ).replaceAll(RegExp('[ー−]'), '-');
      final quantity = _parseQuantity(line, lotNumber);
      final remarks = _parseRemarks(line);

      final hasUsefulValue =
          length != null ||
          lotNumber.isNotEmpty ||
          quantity != null ||
          remarks.isNotEmpty;

      if (!hasUsefulValue) {
        continue;
      }

      lines.add(
        DeliveryNoteOcrLine(
          steelType: steelType.isNotEmpty ? steelType : lastSteelType,
          diameter: diameter.isNotEmpty ? diameter : lastDiameter,
          length: length,
          quantity: quantity,
          steelLotNumber: lotNumber,
          remarks: remarks,
        ),
      );
    }

    return DeliveryNoteOcrResult(
      deliveryDate: deliveryDate,
      rawText: text,
      lines: lines.isEmpty ? [DeliveryNoteOcrLine()] : lines,
    );
  }

  static String _normalizeLine(String value) {
    return value
        .replaceAll('×', 'x')
        .replaceAll('✕', 'x')
        .replaceAll('Ｘ', 'x')
        .replaceAll('ｘ', 'x')
        .replaceAll('　', ' ')
        .trim();
  }

  static DateTime? _parseDate(String text) {
    final japaneseDate = RegExp(
      r'(\d{4})\s*年\s*(\d{1,2})\s*月\s*(\d{1,2})\s*日',
    ).firstMatch(text);
    if (japaneseDate != null) {
      return _dateFromParts(
        japaneseDate.group(1),
        japaneseDate.group(2),
        japaneseDate.group(3),
      );
    }

    final slashDate = RegExp(
      r'(\d{4})[/.年-](\d{1,2})[/.月-](\d{1,2})',
    ).firstMatch(text);
    if (slashDate != null) {
      return _dateFromParts(
        slashDate.group(1),
        slashDate.group(2),
        slashDate.group(3),
      );
    }

    final shortSlashDate = RegExp(
      r'(\d{2})[/.年-](\d{1,2})[/.月-](\d{1,2})',
    ).firstMatch(text);
    if (shortSlashDate != null) {
      final year = int.tryParse(shortSlashDate.group(1) ?? '');
      if (year != null) {
        return _dateFromParts(
          (2000 + year).toString(),
          shortSlashDate.group(2),
          shortSlashDate.group(3),
        );
      }
    }

    return null;
  }

  static DateTime? _dateFromParts(String? year, String? month, String? day) {
    final parsedYear = int.tryParse(year ?? '');
    final parsedMonth = int.tryParse(month ?? '');
    final parsedDay = int.tryParse(day ?? '');
    if (parsedYear == null || parsedMonth == null || parsedDay == null) {
      return null;
    }
    return DateTime(parsedYear, parsedMonth, parsedDay);
  }

  static String _firstMatch(String text, RegExp pattern) {
    return pattern.firstMatch(text)?.group(0)?.trim() ?? '';
  }

  static double? _parseLength(String line, {required bool diameterFound}) {
    final diameterWithLength = RegExp(
      r'D\s*\d{2}\s*x\s*(\d{1,2}(?:[.,]\d{1,2})?)',
      caseSensitive: false,
    ).firstMatch(line);
    if (diameterWithLength != null) {
      return double.tryParse(diameterWithLength.group(1)!.replaceAll(',', '.'));
    }

    final numbers = RegExp(r'\b\d{1,2}[.,]\d{1,2}\b')
        .allMatches(line)
        .map((match) => match.group(0)!.replaceAll(',', '.'))
        .toList();
    if (numbers.isEmpty) {
      return null;
    }

    return double.tryParse(numbers.first);
  }

  static int? _parseQuantity(String line, String lotNumber) {
    var cleaned = line;
    if (lotNumber.isNotEmpty) {
      cleaned = cleaned.replaceFirst(lotNumber, ' ');
    }
    cleaned = cleaned.replaceAll(RegExp(r'\d{1,2}[.,]\d{1,2}'), ' ');
    cleaned = cleaned.replaceAll(
      RegExp(r'\bD\s*\d{2}\b', caseSensitive: false),
      ' ',
    );
    cleaned = cleaned.replaceAll(
      RegExp(r'\bSD\s*\d{3}\b', caseSensitive: false),
      ' ',
    );

    final integers = RegExp(r'\b\d{1,4}\b')
        .allMatches(cleaned)
        .map((match) => int.tryParse(match.group(0)!))
        .whereType<int>()
        .toList();
    if (integers.isEmpty) {
      return null;
    }
    return integers.last;
  }

  static String _parseRemarks(String line) {
    final keywords = ['支給', '備考', '注意', '指定'];
    return keywords.any(line.contains) ? line : '';
  }
}
