import 'package:app2_unit_converter/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('temperature converter calculates Fahrenheit', (tester) async {
    await tester.pumpWidget(const CalculatorApp());
    await tester.enterText(find.byType(TextField).first, '100');
    await tester.tap(find.text('Convert'));
    await tester.pumpAndSettle();
    expect(find.text('212.00 °F'), findsOneWidget);
  });

  testWidgets('CGPA tab adds and removes a course', (tester) async {
    await tester.pumpWidget(const CalculatorApp());
    await tester.tap(find.text('CGPA calculator'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'CSC 307');
    await tester.enterText(find.byType(TextFormField).at(1), '3');
    await tester.tap(find.text('Add course'));
    await tester.pumpAndSettle();
    expect(find.text('CSC 307'), findsOneWidget);
    expect(find.text('5.00'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove course'));
    await tester.pumpAndSettle();
    expect(find.text('CSC 307'), findsNothing);
  });
}
