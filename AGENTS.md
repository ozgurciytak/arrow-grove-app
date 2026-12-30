# Arrow Grove – ajan kuralları

- Oyun: dokun-kaçır ok bulmacası + bahçe onarma meta oyunu. Yerel mobil uygulama (Android ve iOS), dikey ekran, tek elle oynanır.
- Yığın: Flutter (Dart 3) + Flame. Web hedefi YOK; tarayıcıya derleme veya web önizleme ile ilerleme.
- Oyun kuralları `lib/core` içinde saf Dart'tır; Flutter'a, Flame'e veya `dart:ui`'a dokunmaz.
- Her faz sonunda: `flutter analyze` ve `flutter test` temiz geçmeli. Geçmiyorsa fazı bitirme.
- Görsel işlerde uygulamayı Android emülatöründe (veya bağlı cihazda) `flutter run` ile aç, ekran görüntüsü al ve artifact olarak ekle.
- Reklam, satın alma ve analitik yalnızca `lib/services` arayüzlerinden çağrılır (soyut sınıf + sahte uygulama); gerçek SDK sonra takılır.
- Telifli oyunlardan isim, görsel veya seviye kopyalama. Tüm içerik özgün olmalı.
- Her görevde önce kısa bir plan yaz, bitince neyi test ettiğini listele.

## Durum – İLK İŞ

Bu proje, Flutter ve Dart olmayan bir ortamda yazıldı. Hiçbir Dart kodu derlenmedi veya çalıştırılmadı. Sırayla yap:

1. `flutter --version` ile kurulumu doğrula.
2. `flutter create --platforms=android,ios --project-name arrow_grove .` çalıştır. Bu komut `android/` ve `ios/` klasörlerini üretir. Sonra `lib/` ve `test/` içindeki dosyaların değişmediğini kontrol et; değiştiyse bu dosyaların özgün hallerini geri yükle (özellikle `lib/main.dart`).
3. `flutter pub get`, `flutter analyze`, `flutter test` çalıştır. Hata çıkarsa düzelt; bunlar yazılmış ama hiç çalıştırılmamış kodlardır.
4. Android emülatöründe `flutter run` ile aç; menüdeki "Oyna" butonunun seviye ekranına geçtiğini doğrula.

Ardından Faz 2'ye geç: Flame ile seviye ekranında `lib/core` ile üretilen seviyeyi çiz.

## Kural özeti

- Taş = `Tile(x, y, dir)`. Bir taş, okunun yönündeki hücrelerin hepsi boşsa tahtadan çıkar.
- Taş çıkarmak başka bir taşı asla kapatmaz, yalnızca açar. Bu yüzden seviye, açık taşları sırayla çıkararak çözülür ve çözüm sırası önemli değildir.
- Üretici çözümü tersten kurar: son çıkacak taşı önce yerleştirir. Her yeni taşın yolu, önceden yerleştirilmiş taşlardan boş kalır.
- Aynı tohum aynı seviyeyi üretmelidir (günlük meydan okuma buna dayanır).
