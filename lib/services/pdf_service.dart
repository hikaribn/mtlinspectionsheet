import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/appearance_check.dart';
import '../models/inspection_item.dart';
import '../models/inspection_report.dart';
import '../models/stamp_info.dart';

class PdfService {
  static final _dateFormat = DateFormat('yyyy 年 MM 月 dd 日');
  static const double _itemRowHeight = 78;
  static const double _inspectionLineHeight = 12.5;

  static Future<Uint8List> generateInspectionReportPdf(
    InspectionReport report,
  ) async {
    final japaneseFont = await _loadJapaneseFont();
    final theme = pw.ThemeData.withFont(base: japaneseFont, bold: japaneseFont);
    final document = pw.Document(theme: theme);

    document.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.fromLTRB(_mm(20), 14, _mm(10), 14),
        ),
        build: (_) => [
          _overviewTable(report),
          pw.SizedBox(height: 8),
          _detailTable(report),
          pw.SizedBox(height: 8),
          _notes(),
        ],
      ),
    );

    return document.save();
  }

  static Future<Uint8List> buildInspectionReport(InspectionReport report) {
    return generateInspectionReportPdf(report);
  }

  static double _mm(double value) => value * PdfPageFormat.mm;

  static Future<pw.Font> _loadJapaneseFont() async {
    final fontData = await rootBundle.load(
      'assets/fonts/hpsimplifiedjpan-regular.ttf',
    );
    return pw.Font.ttf(fontData);
  }

  static pw.Widget _overviewTable(InspectionReport report) {
    return pw.Container(
      height: 90,
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.black, width: 0.8),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(child: _overviewLeftTable(report)),
          pw.Container(width: 0.8, color: PdfColors.black),
          pw.Container(width: 120, child: _overviewStampTable(report)),
        ],
      ),
    );
  }

  static pw.Widget _overviewLeftTable(InspectionReport report) {
    return pw.Column(
      children: [
        pw.Container(
          height: 34,
          decoration: const pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(width: 0.8)),
          ),
          child: pw.Row(
            children: [
              pw.Expanded(
                child: pw.Center(
                  child: pw.Text(
                    '受入検査表',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ),
              _overviewLabelCell('材料名', width: 48, showTopBorder: false),
              _overviewValueCell(
                report.materialName,
                width: 76,
                showTopBorder: false,
              ),
            ],
          ),
        ),
        _overviewInfoRow('物件名', report.projectName, bottomBorderWidth: 1.2),
        _overviewInfoRow('納入日', _dateFormat.format(report.receivingDate)),
      ],
    );
  }

  static pw.Widget _overviewStampTable(InspectionReport report) {
    return pw.Table(
      border: const pw.TableBorder(
        verticalInside: pw.BorderSide(color: PdfColors.black, width: 0.8),
        horizontalInside: pw.BorderSide(color: PdfColors.black, width: 0.8),
      ),
      columnWidths: const {0: pw.FlexColumnWidth(), 1: pw.FlexColumnWidth()},
      children: [
        pw.TableRow(children: [_stampHeaderCell('課長'), _stampHeaderCell('検査')]),
        pw.TableRow(
          children: [
            _stampCell(report.managerStamp, show: report.showManagerStamp),
            _stampCell(report.inspectorStamp, show: report.showInspectorStamp),
          ],
        ),
      ],
    );
  }

  static pw.Widget _overviewInfoRow(
    String label,
    String value, {
    double bottomBorderWidth = 0.8,
  }) {
    return pw.Container(
      height: 28,
      child: pw.Row(
        children: [
          _overviewLabelCell(
            label,
            width: 58,
            showTopBorder: false,
            bottomBorderWidth: bottomBorderWidth,
          ),
          pw.Expanded(
            child: _overviewValueCell(
              value.isEmpty ? ' ' : value,
              showTopBorder: false,
              bottomBorderWidth: bottomBorderWidth,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _overviewLabelCell(
    String text, {
    double? width,
    bool showTopBorder = true,
    double bottomBorderWidth = 0,
  }) {
    return pw.Container(
      width: width,
      height: double.infinity,
      alignment: pw.Alignment.center,
      decoration: pw.BoxDecoration(
        color: const PdfColor.fromInt(0xFFF1F1F1),
        border: pw.Border(
          left: const pw.BorderSide(color: PdfColors.black, width: 0.8),
          top: showTopBorder
              ? const pw.BorderSide(color: PdfColors.black, width: 0.8)
              : pw.BorderSide.none,
          bottom: bottomBorderWidth > 0
              ? pw.BorderSide(color: PdfColors.black, width: bottomBorderWidth)
              : pw.BorderSide.none,
        ),
      ),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
      ),
    );
  }

  static pw.Widget _overviewValueCell(
    String text, {
    double? width,
    bool showTopBorder = true,
    double bottomBorderWidth = 0,
  }) {
    return pw.Container(
      width: width,
      height: double.infinity,
      alignment: pw.Alignment.centerLeft,
      padding: const pw.EdgeInsets.symmetric(horizontal: 6),
      decoration: pw.BoxDecoration(
        border: pw.Border(
          left: const pw.BorderSide(color: PdfColors.black, width: 0.8),
          top: showTopBorder
              ? const pw.BorderSide(color: PdfColors.black, width: 0.8)
              : pw.BorderSide.none,
          bottom: bottomBorderWidth > 0
              ? pw.BorderSide(color: PdfColors.black, width: bottomBorderWidth)
              : pw.BorderSide.none,
        ),
      ),
      child: pw.Text(text, style: const pw.TextStyle(fontSize: 8.5)),
    );
  }

  static pw.Widget _stampHeaderCell(String label) {
    return pw.Container(
      height: 22,
      alignment: pw.Alignment.center,
      color: const PdfColor.fromInt(0xFFF1F1F1),
      child: pw.Text(
        label,
        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
      ),
    );
  }

  static pw.Widget _stampCell(StampInfo stamp, {required bool show}) {
    return pw.Container(
      height: 68,
      alignment: pw.Alignment.center,
      child: show ? _stamp(stamp) : pw.SizedBox(),
    );
  }

  static pw.Widget _stamp(StampInfo stamp) {
    return pw.Container(
      width: 52,
      height: 52,
      decoration: pw.BoxDecoration(
        shape: pw.BoxShape.circle,
        border: pw.Border.all(color: PdfColors.red700, width: 1.2),
      ),
      child: pw.Column(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          _stampText(stamp.upperText.isEmpty ? stamp.title : stamp.upperText),
          pw.Container(
            width: 45,
            margin: const pw.EdgeInsets.symmetric(vertical: 1.7),
            padding: const pw.EdgeInsets.symmetric(vertical: 1.8),
            alignment: pw.Alignment.center,
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                top: pw.BorderSide(color: PdfColors.red700, width: 0.5),
                bottom: pw.BorderSide(color: PdfColors.red700, width: 0.5),
              ),
            ),
            child: _stampText(stamp.centerText),
          ),
          _stampText(stamp.lowerText),
        ],
      ),
    );
  }

  static pw.Widget _stampText(String text) {
    return pw.Text(
      text.isEmpty ? ' ' : text,
      maxLines: 1,
      textAlign: pw.TextAlign.center,
      style: pw.TextStyle(
        color: PdfColors.red700,
        fontSize: 7.4,
        fontWeight: pw.FontWeight.bold,
      ),
    );
  }

  static pw.Widget _detailTable(InspectionReport report) {
    final rows = <pw.TableRow>[
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFEDEDED)),
        children: [
          _textCell('種別\n(鉄筋径、鋼種)', header: true),
          _textCell('納入\n数量', header: true, align: pw.TextAlign.center),
          _textCell('NO', header: true, align: pw.TextAlign.center),
          _textCell('外観\n検査', header: true, align: pw.TextAlign.center),
          _textCell('納品書', header: true, align: pw.TextAlign.center),
          _textCell('JIS\nマーク', header: true, align: pw.TextAlign.center),
          _textCell('材料検査\n証明書', header: true, align: pw.TextAlign.center),
          _textCell('製鋼番号', header: true),
          _textCell('判定', header: true, align: pw.TextAlign.center),
          _textCell('備考', header: true),
        ],
      ),
    ];

    for (final item in report.items) {
      rows.add(_itemRow(item));
    }

    if (report.items.isEmpty) {
      rows.add(
        pw.TableRow(
          children: [
            _textCell('明細が登録されていません', minHeight: 64),
            for (var i = 0; i < 9; i++) _textCell('', minHeight: 64),
          ],
        ),
      );
    }

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey700, width: 0.5),
      columnWidths: const {
        0: pw.FixedColumnWidth(77),
        1: pw.FixedColumnWidth(41),
        2: pw.FixedColumnWidth(31),
        3: pw.FixedColumnWidth(55),
        4: pw.FixedColumnWidth(43),
        5: pw.FixedColumnWidth(49),
        6: pw.FixedColumnWidth(49),
        7: pw.FixedColumnWidth(67),
        8: pw.FixedColumnWidth(52),
        9: pw.FixedColumnWidth(46),
      },
      children: rows,
    );
  }

  static pw.TableRow _itemRow(InspectionItem item) {
    final checks = _normalizedChecks(item);

    return pw.TableRow(
      children: [
        _blockCell(_typeText(item), minHeight: _itemRowHeight),
        _blockCell(item.quantity.toString(), align: pw.TextAlign.center),
        _stackedCell(
          checks.map((check) => check.no.toString()).toList(),
          align: pw.TextAlign.center,
        ),
        _appearanceStackedCell(checks),
        _blockCell(
          item.deliveryNoteChecked ? '✓' : 'なし',
          align: pw.TextAlign.center,
        ),
        _blockCell(
          item.jisMarkChecked ? '✓' : 'なし',
          align: pw.TextAlign.center,
        ),
        _blockCell(
          item.millSheetChecked ? '✓' : 'なし',
          align: pw.TextAlign.center,
        ),
        _blockCell(_normalizeMultilineText(item.steelLotNumber)),
        _widgetCell(
          _judgmentStamp(item.judgment),
          minHeight: _itemRowHeight,
          align: pw.TextAlign.center,
        ),
        _blockCell(item.remarks),
      ],
    );
  }

  static pw.Widget _stackedCell(
    List<String> values, {
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    return _widgetCell(
      pw.Column(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: values
            .map(
              (value) => pw.Container(
                height: _inspectionLineHeight,
                alignment: align == pw.TextAlign.center
                    ? pw.Alignment.center
                    : pw.Alignment.centerLeft,
                child: pw.Text(
                  value,
                  textAlign: align,
                  style: const pw.TextStyle(fontSize: 7.5),
                ),
              ),
            )
            .toList(),
      ),
      minHeight: _itemRowHeight,
      align: align,
    );
  }

  static pw.Widget _appearanceStackedCell(List<AppearanceCheck> checks) {
    return _widgetCell(
      pw.Column(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: checks
            .map(
              (check) => pw.Container(
                height: _inspectionLineHeight,
                alignment: pw.Alignment.center,
                child: _appearanceResult(check.result),
              ),
            )
            .toList(),
      ),
      minHeight: _itemRowHeight,
      align: pw.TextAlign.center,
    );
  }

  static List<AppearanceCheck> _normalizedChecks(InspectionItem item) {
    if (item.appearanceChecks.isEmpty) {
      return InspectionItem.defaultAppearanceChecks(5);
    }

    final checks =
        item.appearanceChecks.map((check) => check.copyWith()).toList()
          ..sort((a, b) => a.no.compareTo(b.no));

    if (checks.length >= 5) {
      return checks.take(5).toList();
    }

    return [
      ...checks,
      for (var i = checks.length + 1; i <= 5; i++) AppearanceCheck(no: i),
    ];
  }

  static String _typeText(InspectionItem item) {
    final length = item.length == 0 ? '' : item.length.toStringAsFixed(2);
    final secondLine = [
      item.diameter,
      if (length.isNotEmpty) '×$length',
    ].join();
    return [
      item.steelType,
      secondLine,
    ].where((line) => line.isNotEmpty).join('\n');
  }

  static pw.Widget _appearanceResult(String result) {
    final normalized = result.trim();

    return pw.Text(
      normalized == '否' ? '否' : '良',
      textAlign: pw.TextAlign.center,
      style: const pw.TextStyle(fontSize: 7.5),
    );
  }

  static pw.Widget _judgmentStamp(String judgment) {
    final text = judgment.isEmpty ? '-' : judgment;
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.red700, width: 1),
        borderRadius: pw.BorderRadius.circular(3),
      ),
      child: pw.Text(
        text,
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(
          color: PdfColors.red700,
          fontSize: 8,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  static pw.Widget _notes() {
    const notes = [
      '1) 納品書との照合確認',
      '2) JISマークの確認',
      '3) 材料検査証明書（ミルシート）確認',
      '4) トラック1台を1ロットとしサイズ毎に5本を抜取り、外観検査を行う',
      '   （外観検査項目：変形、サビ、キズ、汚れ）',
      '5) 検査の判定は合否で表す',
    ];

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: notes
                .map(
                  (note) => pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 1.5),
                    child: pw.Text(
                      note,
                      style: const pw.TextStyle(fontSize: 7.2),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        pw.SizedBox(width: 12),
        pw.Text(
          '※支給品は備考欄に記載すること',
          style: pw.TextStyle(fontSize: 7.2, fontWeight: pw.FontWeight.bold),
        ),
      ],
    );
  }

  static pw.Widget _blockCell(
    String text, {
    double minHeight = _itemRowHeight,
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    return _widgetCell(
      pw.Text(text, textAlign: align, style: const pw.TextStyle(fontSize: 7.5)),
      minHeight: minHeight,
      align: align,
    );
  }

  static String _normalizeMultilineText(String text) {
    return text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  }

  static pw.Widget _textCell(
    String text, {
    bool header = false,
    double minHeight = 22,
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    return _widgetCell(
      pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: header ? 6.2 : 7.5,
          fontWeight: header ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
      minHeight: minHeight,
      align: align,
      header: header,
    );
  }

  static pw.Widget _widgetCell(
    pw.Widget child, {
    bool header = false,
    double minHeight = 22,
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    return pw.Container(
      constraints: pw.BoxConstraints(minHeight: minHeight),
      padding: const pw.EdgeInsets.symmetric(horizontal: 2.5, vertical: 3),
      alignment: align == pw.TextAlign.center
          ? pw.Alignment.center
          : pw.Alignment.centerLeft,
      color: header ? const PdfColor.fromInt(0xFFEDEDED) : null,
      child: child,
    );
  }
}
