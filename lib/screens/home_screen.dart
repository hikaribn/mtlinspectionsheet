import 'package:flutter/material.dart';

import '../widgets/home_menu_card.dart';
import 'report_overview_screen.dart';
import 'saved_report_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FBFF),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFF3FAFF), Color(0xFFE4F2FF)],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              const _HomeHeader(),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(22, 26, 22, 0),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Column(
                          children: [
                            const _AppIdentity(),
                            const SizedBox(height: 28),
                            HomeMenuCard(
                              icon: Icons.note_add_rounded,
                              title: '新しい検査表を作成',
                              subtitle: '新しい検査表を作成します',
                              onTap: () => _openNewReport(context),
                            ),
                            const SizedBox(height: 18),
                            HomeMenuCard(
                              icon: Icons.format_list_bulleted_rounded,
                              title: '過去データ一覧',
                              subtitle: '過去に作成した検査表を確認・編集します',
                              onTap: () => _openSavedReports(context),
                            ),
                            const SizedBox(height: 18),
                            HomeMenuCard(
                              icon: Icons.picture_as_pdf_rounded,
                              title: 'PDF出力済みデータ確認',
                              subtitle: 'PDF出力済みの検査表を確認します',
                              iconColor: const Color(0xFFE53935),
                              onTap: () => _showComingSoon(context),
                            ),
                            const SizedBox(height: 28),
                            const _ConstructionDecoration(),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openNewReport(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ReportOverviewScreen()),
    );
  }

  void _openSavedReports(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SavedReportListScreen()),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('この機能は後で実装します')));
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 132,
      alignment: Alignment.bottomCenter,
      padding: const EdgeInsets.only(bottom: 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B56C5), Color(0xFF004AAE), Color(0xFF0069D9)],
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x260047A8),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Text(
        'ホーム',
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

class _AppIdentity extends StatelessWidget {
  const _AppIdentity();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 92,
          height: 92,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFE7F2FF),
          ),
          child: const Icon(
            Icons.fact_check_rounded,
            color: Color(0xFF1264C8),
            size: 62,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          '材料受入検査表作成',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: const Color(0xFF071A33),
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '材料受入検査表作成アプリ',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: const Color(0xFF687284),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _ConstructionDecoration extends StatelessWidget {
  const _ConstructionDecoration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned.fill(child: CustomPaint(painter: _ConstructionPainter())),
          Positioned(
            left: 12,
            bottom: 18,
            child: Transform.rotate(
              angle: -0.08,
              child: const Icon(
                Icons.view_stream_rounded,
                color: Color(0x8A7890A8),
                size: 86,
              ),
            ),
          ),
          Positioned(
            left: 104,
            bottom: 22,
            child: Row(
              children: List.generate(
                3,
                (index) => Container(
                  width: 26,
                  height: 26,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0x9A7890A8),
                      width: 6,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            right: 30,
            bottom: 54,
            child: Icon(
              Icons.precision_manufacturing_rounded,
              color: Color(0x5590B7DB),
              size: 86,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConstructionPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x3390B7DB);
    final linePaint = Paint()
      ..color = const Color(0x6690B7DB)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final ground = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.36,
        size.height * 0.64,
        size.width,
        size.height * 0.72,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(ground, paint);

    for (var i = 0; i < 8; i++) {
      final x = i * size.width / 7;
      final height = 38.0 + (i % 3) * 18;
      final rect = Rect.fromLTWH(
        x - 12,
        size.height * 0.76 - height,
        24,
        height,
      );
      canvas.drawRect(rect, paint);
      canvas.drawLine(rect.topLeft, rect.bottomRight, linePaint);
      canvas.drawLine(rect.topRight, rect.bottomLeft, linePaint);
    }

    final craneBaseX = size.width * 0.70;
    final craneBaseY = size.height * 0.68;
    canvas.drawLine(
      Offset(craneBaseX, craneBaseY),
      Offset(craneBaseX, size.height * 0.18),
      linePaint,
    );
    canvas.drawLine(
      Offset(craneBaseX - 78, size.height * 0.22),
      Offset(craneBaseX + 86, size.height * 0.18),
      linePaint,
    );
    canvas.drawLine(
      Offset(craneBaseX + 86, size.height * 0.18),
      Offset(craneBaseX + 86, size.height * 0.31),
      linePaint,
    );
    canvas.drawLine(
      Offset(craneBaseX - 78, size.height * 0.22),
      Offset(craneBaseX, size.height * 0.31),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
