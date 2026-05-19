import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mtlinspectionsheet/main.dart';

void main() {
  testWidgets('shows home, overview, and detail input form', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const MaterialInspectionApp());

    expect(find.text('材料受入検査表作成'), findsOneWidget);
    expect(find.text('ホーム'), findsOneWidget);
    expect(find.text('新しい検査表を作成'), findsOneWidget);
    expect(find.text('過去データ一覧'), findsOneWidget);
    expect(find.text('PDF出力済みデータ確認'), findsOneWidget);

    await tester.tap(find.text('新しい検査表を作成'));
    await tester.pumpAndSettle();

    expect(find.text('概要入力'), findsOneWidget);
    expect(find.text('基本情報'), findsOneWidget);
    expect(find.text('課長スタンプ'), findsOneWidget);
    expect(find.text('明細入力へ進む'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, '物件名'), 'テスト物件');
    await tester.tap(find.text('明細入力へ進む'));
    await tester.pumpAndSettle();

    expect(find.text('検査明細入力'), findsOneWidget);
    expect(find.text('追加済み明細：0件'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, '種別'), 'SD295');
    await tester.enterText(find.widgetWithText(TextFormField, '鉄筋径'), 'D16');
    await tester.enterText(find.widgetWithText(TextFormField, '長さ'), '10.00');
    await tester.enterText(find.widgetWithText(TextFormField, '納入数量'), '74');
    await tester.enterText(
      find.widgetWithText(TextFormField, '製鋼番号'),
      '23-1561',
    );
    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, '備考'), 'テスト備考');
    await tester.tap(find.text('明細を追加'));
    await tester.pumpAndSettle();

    expect(find.text('明細を追加しました'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 1200));
    await tester.pumpAndSettle();

    expect(find.text('追加済み明細：1件'), findsOneWidget);

    await tester.tap(find.text('一覧へ進む'));
    await tester.pumpAndSettle();

    expect(find.text('検査結果一覧'), findsOneWidget);
    expect(find.text('No.1'), findsOneWidget);
    expect(find.text('SD295 D16 × 10.00'), findsOneWidget);

    await tester.tap(find.text('PDFプレビューへ進む'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('PDFプレビュー'), findsOneWidget);
  });
}
