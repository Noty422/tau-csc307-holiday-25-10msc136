import 'package:app4_notes_app/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('creates and searches a note', (tester) async {
    await tester.pumpWidget(const NotesApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('New note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Holiday plan');
    await tester.enterText(find.byType(TextField).last, 'Visit the library');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Holiday plan'), findsOneWidget);
    await tester.enterText(find.byType(SearchBar), 'library');
    await tester.pumpAndSettle();
    expect(find.text('Holiday plan'), findsOneWidget);
  });
}
