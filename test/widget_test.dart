import 'package:flutter_test/flutter_test.dart';
import 'package:waroeng_sr_flutter/main.dart';

void main() {
  testWidgets('WaroengSrApp renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const WaroengSrApp());
    await tester.pumpAndSettle();

    expect(find.byType(WaroengSrApp), findsOneWidget);
    expect(find.textContaining('Waroeng SR'), findsWidgets);
  });
}