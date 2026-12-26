import 'package:app1_profile_card/main.dart';
import 'package:app1_profile_card/model/student.dart';
import 'package:material_ui/material_ui.dart' as mui;
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Profile screen displays student details', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProfileApp());

    expect(find.text(Student.name), findsOneWidget);
    expect(find.text(Student.matricNo), findsOneWidget);
    expect(find.text(Student.department), findsOneWidget);
    expect(find.text(Student.email), findsOneWidget);
  });

  testWidgets('Theme switch changes brightness', (WidgetTester tester) async {
    await tester.pumpWidget(const ProfileApp());

    expect(
      tester.widget<mui.MaterialApp>(find.byType(mui.MaterialApp)).themeMode,
      mui.ThemeMode.light,
    );

    await tester.tap(find.byIcon(mui.Icons.dark_mode_outlined));
    await tester.pump();

    expect(
      tester.widget<mui.MaterialApp>(find.byType(mui.MaterialApp)).themeMode,
      mui.ThemeMode.dark,
    );
  });

  testWidgets('Compact Android layout displays profile content', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const mui.Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProfileApp());

    expect(find.text(Student.name), findsOneWidget);
    expect(find.byTooltip('Switch to dark mode'), findsOneWidget);
  });
}
