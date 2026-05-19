import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/inspection_report.dart';
import '../services/local_storage_service.dart';
import 'inspection_item_list_screen.dart';

class SavedReportListScreen extends StatefulWidget {
  const SavedReportListScreen({super.key});

  @override
  State<SavedReportListScreen> createState() => _SavedReportListScreenState();
}

class _SavedReportListScreenState extends State<SavedReportListScreen> {
  static final _dateFormat = DateFormat('yyyy/MM/dd');
  static final _dateTimeFormat = DateFormat('yyyy/MM/dd HH:mm');

  late Future<List<InspectionReport>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _reloadReports();
  }

  void _reloadReports() {
    _reportsFuture = LocalStorageService.loadReports();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FAFF),
      appBar: AppBar(
        title: const Text(
          '過去データ一覧',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue.shade800,
        foregroundColor: const Color(0xFF071A33),
        elevation: 0,
        surfaceTintColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFF4FAFF), Color(0xFFEAF5FF)],
          ),
        ),
        child: SafeArea(
          child: FutureBuilder<List<InspectionReport>>(
            future: _reportsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return _MessageCard(
                  icon: Icons.error_outline_rounded,
                  message: '保存済みデータを読み込めませんでした',
                );
              }

              final reports = snapshot.data ?? [];
              if (reports.isEmpty) {
                return const _MessageCard(
                  icon: Icons.folder_open_rounded,
                  message: '保存済みデータがありません',
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                itemBuilder: (context, index) {
                  final report = reports[index];
                  return _SavedReportCard(
                    report: report,
                    dateFormat: _dateFormat,
                    dateTimeFormat: _dateTimeFormat,
                    onTap: () => _openReport(report),
                    onDelete: () => _confirmDelete(report),
                  );
                },
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemCount: reports.length,
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _openReport(InspectionReport report) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InspectionItemListScreen(report: report.copy()),
      ),
    );
    if (mounted) {
      setState(_reloadReports);
    }
  }

  Future<void> _confirmDelete(InspectionReport report) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('確認'),
        content: const Text('この検査表を削除しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              foregroundColor: Colors.white,
            ),
            child: const Text('削除'),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !mounted) {
      return;
    }

    await LocalStorageService.deleteReport(report.id);
    if (!mounted) {
      return;
    }

    setState(_reloadReports);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('削除しました')));
  }
}

class _SavedReportCard extends StatelessWidget {
  const _SavedReportCard({
    required this.report,
    required this.dateFormat,
    required this.dateTimeFormat,
    required this.onTap,
    required this.onDelete,
  });

  final InspectionReport report;
  final DateFormat dateFormat;
  final DateFormat dateTimeFormat;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      elevation: 6,
      shadowColor: const Color(0x140B4DA2),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFE7F2FF),
                ),
                child: const Icon(
                  Icons.assignment_rounded,
                  color: Color(0xFF1264C8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.projectName.isEmpty
                          ? '物件名未入力'
                          : report.projectName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF071A33),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _ReportLine(label: '材料名', value: report.materialName),
                    _ReportLine(
                      label: '納入日',
                      value: dateFormat.format(report.receivingDate),
                    ),
                    _ReportLine(
                      label: '明細件数',
                      value: '${report.items.length}件',
                    ),
                    _ReportLine(
                      label: '更新日時',
                      value: dateTimeFormat.format(report.updatedAt),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: '削除',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
                color: const Color(0xFFD32F2F),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportLine extends StatelessWidget {
  const _ReportLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          SizedBox(
            width: 68,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF687284), fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(
                color: Color(0xFF071A33),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 38),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFDCEBFA)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF1264C8), size: 42),
            const SizedBox(height: 12),
            Text(message, style: const TextStyle(color: Color(0xFF5C6675))),
          ],
        ),
      ),
    );
  }
}
