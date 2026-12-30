import 'package:arrow_grove/main.dart';
import 'package:arrow_grove/screens/level_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('menüdeki Oyna butonu seviye ekranına geçer', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ArrowGroveApp());
    await tester.pumpAndSettle();
    expect(find.text('Arrow Grove'), findsOneWidget);

    // Eğer ilk gün giriş ödülü modalı açıldıysa kapat
    final rewardButton = find.text('Harika!');
    if (rewardButton.evaluate().isNotEmpty) {
      await tester.tap(rewardButton);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Oyna'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(LevelScreen), findsOneWidget);
    expect(find.text('Seviye 1'), findsOneWidget);
  });
}
