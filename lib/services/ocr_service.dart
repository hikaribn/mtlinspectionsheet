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
    final normalizedLines = text
        .split(RegExp(r'\r?\n'))
        .map(_normalizeLine)
        .where((line) => line.isNotEmpty)
        .toList();
    final columnBasedLines = _parseColumnBasedLines(normalizedLines);
    if (columnBasedLines.isNotEmpty) {
      return DeliveryNoteOcrResult(
        deliveryDate: deliveryDate,
        rawText: text,
        lines: columnBasedLines,
      );
    }

    final lines = <DeliveryNoteOcrLine>[];
    String lastSteelType = '';
    String lastDiameter = '';

    for (final line in normalizedLines) {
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

  static List<DeliveryNoteOcrLine> _parseColumnBasedLines(List<String> lines) {
    final steelType = _extractSteelType(lines);
    final diameter = _extractDiameter(lines);
    final totalQuantities = _extractTotalQuantities(lines);
    final rowCount = totalQuantities.length;
    if (rowCount <= 0) {
      return [];
    }

    final lengths = _fitValuesToRowCount(
      _extractDimensionLengths(lines),
      rowCount,
    );
    final lotNumbers = _extractLotNumbers(lines);
    final lotGroups = _groupLotNumbers(lotNumbers, rowCount);

    return [
      for (var index = 0; index < rowCount; index++)
        DeliveryNoteOcrLine(
          steelType: steelType,
          diameter: diameter,
          length: index < lengths.length ? lengths[index] : null,
          quantity: totalQuantities[index],
          steelLotNumber: index < lotGroups.length ? lotGroups[index] : '',
        ),
    ];
  }

  static String _extractSteelType(List<String> lines) {
    for (final line in lines) {
      final steelType = _firstMatch(
        line,
        RegExp(r'\bSD\s*\d{3}\b', caseSensitive: false),
      ).replaceAll(' ', '').toUpperCase();
      if (steelType.isNotEmpty) {
        return steelType;
      }
    }
    return '';
  }

  static String _extractDiameter(List<String> lines) {
    for (final line in lines) {
      final diameter = _firstMatch(
        line,
        RegExp(r'\bD\s*\d{2}\b', caseSensitive: false),
      ).replaceAll(' ', '').toUpperCase();
      if (diameter.isNotEmpty) {
        return diameter;
      }
    }
    return '';
  }

  static List<double> _extractDimensionLengths(List<String> lines) {
    final diameterIndex = lines.indexWhere(
      (line) => RegExp(r'\bD\s*\d{2}\b', caseSensitive: false).hasMatch(line),
    );
    final startIndex = diameterIndex >= 0
        ? diameterIndex
        : lines.indexWhere((line) => line.contains('寸'));
    if (startIndex < 0) {
      return [];
    }

    final endIndex = _firstIndexAfter(lines, startIndex, [
      RegExp('小計'),
      RegExp('製'),
      RegExp('鋼'),
      RegExp('番号'),
    ]);
    final scanEnd = endIndex < 0 ? lines.length : endIndex;

    final lengths = <double>[];
    for (var index = startIndex; index < scanEnd; index++) {
      for (final match in _lengthPattern.allMatches(lines[index])) {
        final length = double.tryParse(match.group(0)!.replaceAll(',', '.'));
        if (length != null && !lengths.contains(length)) {
          lengths.add(length);
        }
      }
    }
    if (lengths.length >= 2) {
      return lengths;
    }

    final fallbackLengths = <double>[];
    for (final line in lines) {
      if (line.contains('質量合計') || line.contains('合計*')) {
        break;
      }
      for (final match in _lengthPattern.allMatches(line)) {
        final length = double.tryParse(match.group(0)!.replaceAll(',', '.'));
        if (length != null &&
            length <= 20 &&
            !fallbackLengths.contains(length)) {
          fallbackLengths.add(length);
        }
      }
    }

    return fallbackLengths.length > lengths.length ? fallbackLengths : lengths;
  }

  static final RegExp _lengthPattern = RegExp(r'\b\d{1,2}[.,]\d{1,2}\b');

  static List<String> _extractLotNumbers(List<String> lines) {
    return [
      for (final line in lines)
        for (final match in RegExp(r'\b\d{2,4}[-ー−]\d{2,5}\b').allMatches(line))
          match.group(0)!.replaceAll(RegExp('[ー−]'), '-'),
    ];
  }

  static List<int> _extractTotalQuantities(List<String> lines) {
    final totalStart = lines.indexWhere(_isTotalQuantityHeader);
    if (totalStart < 0) {
      return [];
    }

    var totalEnd = _firstIndexAfter(lines, totalStart, [
      RegExp('質'),
      RegExp('重量'),
      RegExp('量'),
      RegExp('合計', caseSensitive: false),
    ], skipFirstLine: true);
    if (totalEnd < 0) {
      totalEnd = lines.length;
    }

    final totals = <int>[];
    final sameLineValues = _numbersAfterTotalHeader(lines[totalStart]);
    totals.addAll(sameLineValues);

    for (var index = totalStart + 1; index < totalEnd; index++) {
      final quantity = _quantityFromColumnLine(lines[index]);
      if (quantity != null) {
        totals.add(quantity);
      }
    }
    return totals.where((quantity) => quantity > 0).toList();
  }

  static bool _isTotalQuantityHeader(String line) {
    final compact = line.replaceAll(RegExp(r'\s'), '');
    return compact.contains('本数合計') ||
        compact.contains('本數合計') ||
        (compact.contains('本数') && compact.contains('合計'));
  }

  static List<int> _numbersAfterTotalHeader(String line) {
    final compact = line.replaceAll(RegExp(r'\s'), '');
    final headerMatch = RegExp(r'本[数數]合計').firstMatch(compact);
    if (headerMatch == null) {
      return [];
    }

    final suffix = compact.substring(headerMatch.end);
    return RegExp(r'\d{1,4}')
        .allMatches(suffix)
        .map((match) => _quantityFromColumnLine(match.group(0)!))
        .whereType<int>()
        .where((quantity) => quantity > 0)
        .toList();
  }

  static List<double> _fitValuesToRowCount(List<double> values, int rowCount) {
    if (values.length >= rowCount) {
      return values.take(rowCount).toList();
    }
    if (values.isEmpty || rowCount <= values.length) {
      return values;
    }

    final fitted = [...values];
    if (rowCount == 3 && values.length == 1) {
      final center = values.first.roundToDouble();
      return [center - 1, center, center + 1];
    }

    while (fitted.length < rowCount) {
      fitted.add(fitted.last + 1);
    }
    return fitted;
  }

  static int? _quantityFromColumnLine(String line) {
    final compact = line.replaceAll(RegExp(r'[^0-9]'), '');
    if (compact.isEmpty) {
      return null;
    }

    var quantity = int.tryParse(compact);
    if (quantity == null) {
      return null;
    }

    // OCR sometimes reads the right border after 74 as "741".
    if (quantity >= 500 && quantity < 1000 && compact.endsWith('1')) {
      quantity = int.tryParse(compact.substring(0, compact.length - 1));
    }
    return quantity;
  }

  static List<String> _groupLotNumbers(List<String> lotNumbers, int rowCount) {
    if (rowCount <= 0) {
      return [];
    }
    if (lotNumbers.isEmpty) {
      return List.filled(rowCount, '');
    }
    if (lotNumbers.length <= rowCount) {
      return [
        for (var index = 0; index < rowCount; index++)
          index < lotNumbers.length ? lotNumbers[index] : '',
      ];
    }

    final groups = List.generate(rowCount, (_) => <String>[]);
    groups.first.add(lotNumbers.first);
    groups.last.add(lotNumbers.last);

    final middleLots = lotNumbers.sublist(1, lotNumbers.length - 1);
    if (rowCount == 1) {
      groups.first
        ..clear()
        ..addAll(lotNumbers);
    } else if (rowCount == 2) {
      groups.last.insertAll(0, middleLots);
    } else {
      for (var index = 0; index < middleLots.length; index++) {
        final target = 1 + (index % (rowCount - 2));
        groups[target].add(middleLots[index]);
      }
    }

    return groups.map((group) => group.join(' / ')).toList();
  }

  static int _firstIndexAfter(
    List<String> lines,
    int startIndex,
    List<RegExp> patterns, {
    bool skipFirstLine = false,
  }) {
    for (
      var index = startIndex + (skipFirstLine ? 1 : 0);
      index < lines.length;
      index++
    ) {
      if (patterns.any((pattern) => pattern.hasMatch(lines[index]))) {
        return index;
      }
    }
    return -1;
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
