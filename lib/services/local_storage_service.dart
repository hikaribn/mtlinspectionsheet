import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/inspection_report.dart';

class LocalStorageService {
  static const _storageKey = 'inspection_reports';
  static const _maxStoredReportCount = 10;

  static Future<List<InspectionReport>> loadReports() async {
    final preferences = await SharedPreferences.getInstance();
    final savedJsonList = preferences.getStringList(_storageKey) ?? [];

    final reports = <InspectionReport>[];
    for (final savedJson in savedJsonList) {
      try {
        final decoded = jsonDecode(savedJson);
        if (decoded is Map<String, dynamic>) {
          reports.add(InspectionReport.fromJson(decoded));
        }
      } catch (_) {
        // 壊れた保存データが混ざっても、他のデータは読み込めるようにします。
      }
    }

    final latestReports = _latestReports(reports);
    if (latestReports.length != reports.length) {
      await _saveReports(latestReports);
    }
    return latestReports;
  }

  static Future<void> saveReport(InspectionReport report) async {
    final reports = await loadReports();
    final reportToSave = report.copyWith(updatedAt: DateTime.now());
    final index = reports.indexWhere((saved) => saved.id == report.id);

    if (index >= 0) {
      reports[index] = reportToSave;
    } else {
      reports.add(reportToSave);
    }

    await _saveReports(reports);
  }

  static Future<void> deleteReport(String reportId) async {
    final reports = await loadReports();
    reports.removeWhere((report) => report.id == reportId);
    await _saveReports(reports);
  }

  static Future<InspectionReport?> findReportById(String reportId) async {
    final reports = await loadReports();
    for (final report in reports) {
      if (report.id == reportId) {
        return report;
      }
    }
    return null;
  }

  static Future<void> _saveReports(List<InspectionReport> reports) async {
    final reportsToSave = _latestReports(reports);
    final preferences = await SharedPreferences.getInstance();
    final encodedReports = reportsToSave
        .map((report) => jsonEncode(report.toJson()))
        .toList();
    await preferences.setStringList(_storageKey, encodedReports);
  }

  static List<InspectionReport> _latestReports(List<InspectionReport> reports) {
    final sortedReports = [...reports]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sortedReports.take(_maxStoredReportCount).toList();
  }
}
