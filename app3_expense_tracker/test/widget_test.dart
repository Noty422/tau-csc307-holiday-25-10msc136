import 'package:app3_expense_tracker/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('home shows budget summary and empty state', (tester) async {
    await tester.pumpWidget(const BudgetApp());
    expect(find.text('Available balance'), findsOneWidget);
    expect(find.text('₦0.00'), findsNWidgets(3));
    expect(
      find.text('No transactions yet. Add one to get started.'),
      findsOneWidget,
    );
  });

  testWidgets('transaction form validates empty title', (tester) async {
    await tester.pumpWidget(const BudgetApp());
    await tester.tap(find.text('Add transaction'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save transaction'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a title'), findsOneWidget);
    expect(find.text('Add transaction'), findsOneWidget);
  });
}
