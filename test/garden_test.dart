import 'package:arrow_grove/data/garden_data.dart';
import 'package:arrow_grove/screens/garden_screen.dart';
import 'package:arrow_grove/services/save_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Faz 4 – Bahçe Meta Oyunu & Alan Açma Testleri', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await SaveService.load();
      await SaveService.resetAll();
    });

    test('6 Bahçe Alanı ve Nesne Sayıları GDD ile birebir eşleşir', () {
      expect(allGardenAreas.length, equals(6));

      // GDD Tablosu Kontrolü:
      // Giriş kapısı: 4
      expect(allGardenAreas[0].name, 'Giriş Kapısı');
      expect(allGardenAreas[0].items.length, 4);

      // Gölet: 5
      expect(allGardenAreas[1].name, 'Gölet');
      expect(allGardenAreas[1].items.length, 5);

      // Sera: 5
      expect(allGardenAreas[2].name, 'Sera');
      expect(allGardenAreas[2].items.length, 5);

      // Çiçek tarlası: 6
      expect(allGardenAreas[3].name, 'Çiçek Tarlası');
      expect(allGardenAreas[3].items.length, 6);

      // Köprü ve patika: 6
      expect(allGardenAreas[4].name, 'Köprü ve Patika');
      expect(allGardenAreas[4].items.length, 6);

      // Ağaç evi: 8
      expect(allGardenAreas[5].name, 'Ağaç Evi');
      expect(allGardenAreas[5].items.length, 8);
    });

    test('Alanlar kesinlikle sırayla açılır (Kilit ve Açılma Mantığı)', () {
      final area1 = allGardenAreas[0];
      final area2 = allGardenAreas[1];
      final area3 = allGardenAreas[2];

      final unlocked = <String>{};

      // Başlangıçta sadece Alan 1 açıktır
      expect(isAreaUnlocked(area1, unlocked), isTrue);
      expect(isAreaUnlocked(area2, unlocked), isFalse);
      expect(isAreaUnlocked(area3, unlocked), isFalse);

      // Alan 1 kısmen onarılınca Alan 2 hala kilitli kalmalıdır
      unlocked.addAll([area1.items[0].id, area1.items[1].id]);
      expect(isAreaUnlocked(area2, unlocked), isFalse);

      // Alan 1'in TÜM nesneleri onarılınca Alan 2 açılır
      unlocked.addAll(area1.items.map((i) => i.id));
      expect(isAreaUnlocked(area2, unlocked), isTrue);
      expect(isAreaUnlocked(area3, unlocked), isFalse);

      // Alan 2'nin TÜM nesneleri onarılınca Alan 3 açılır
      unlocked.addAll(area2.items.map((i) => i.id));
      expect(isAreaUnlocked(area3, unlocked), isTrue);
    });

    test('Tohum harcama ve nesne onarımı doğru çalışır', () async {
      await SaveService.addSeeds(20);
      expect(SaveService.data.seedCount, equals(20));

      // Yetersiz tohum harcama başarısız olmalı
      final failSpend = await SaveService.spendSeeds(30);
      expect(failSpend, isFalse);
      expect(SaveService.data.seedCount, equals(20));

      // Başarılı harcama tohumu düşürmeli
      final successSpend = await SaveService.spendSeeds(15);
      expect(successSpend, isTrue);
      expect(SaveService.data.seedCount, equals(5));

      // Nesne onarımı ve varyant seçimi
      await SaveService.unlockGardenItem('gate_door', variant: 2);
      expect(SaveService.data.unlockedGardenItems.contains('gate_door'), isTrue);
      expect(SaveService.data.gardenItemVariants['gate_door'], equals(2));
    });

    testWidgets('GardenScreen sekmeleri ve kilitli alanları doğru render eder', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: GardenScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bahçe Onarımı 🌿'), findsOneWidget);
      expect(find.text('Giriş Kapısı'), findsWidgets);

      // İlk alanın nesneleri listelenir
      expect(find.text('Taş Sütunlar'), findsOneWidget);
      expect(find.text('Gül Kemeri'), findsOneWidget);
    });
  });
}
