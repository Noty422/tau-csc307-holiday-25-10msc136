import 'package:app3_expense_tracker/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('home shows the budget summary and empty state', (tester) async {
    await tester.pumpWidget(const BudgetApp());
    await tester.pumpAndSettle();

    expect(find.text('AVAILABLE BALANCE'), findsOneWidget);
    expect(find.text('Nothing to show yet'), findsOneWidget);
    expect(find.text('₦0'), findsNWidgets(3));
  });

  testWidgets('transaction form validates an empty title', (tester) async {
    await tester.pumpWidget(const BudgetApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add transaction'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save transaction'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a title'), findsOneWidget);
    expect(find.text('Add transaction'), findsOneWidget);
  });

  testWidgets('saving income updates totals and persists the transaction', (
    tester,
  ) async {
    await tester.pumpWidget(const BudgetApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add transaction'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Holiday allowance');
    await tester.enterText(find.byType(TextFormField).at(1), '85000');
    await tester.tap(find.text('This is income'));
    await tester.tap(find.text('Save transaction'));
    await tester.pumpAndSettle();

    expect(find.text('Holiday allowance'), findsOneWidget);
    expect(find.text('₦85,000'), findsNWidgets(2));
    final preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getString('budget_transactions_v1'),
      contains('Holiday allowance'),
    );
  });
}
