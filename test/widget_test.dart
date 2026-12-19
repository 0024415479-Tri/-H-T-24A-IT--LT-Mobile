import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_first_app/main.dart';

void main() {
  testWidgets('Profile card renders widgets and shows SnackBars on tap', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Hồ sơ cá nhân'), findsOneWidget);
    expect(find.text('Nguyễn Văn A'), findsOneWidget);
    expect(find.text('Lập trình viên Flutter'), findsOneWidget);
    expect(find.text('Hà Nội'), findsOneWidget);
    expect(find.text('Flutter Dev'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Xin chào');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();
    expect(find.text('Đã gửi lời nhắn!'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    expect(find.text('Bạn vừa nhấn nút nổi!'), findsOneWidget);
  });
}
