# Arrow Grove — Mobil Yayın Kontrol Listesi

## 1. Derleme & İmzalama

- [ ] `pubspec.yaml` sürüm numarasını güncelle (`version: X.Y.Z+build`)
- [ ] `flutter build apk --release` veya `flutter build appbundle` ile Android APK/AAB üret
- [ ] `flutter build ipa` ile iOS IPA üret (macOS'ta)
- [ ] Android keystore dosyası oluştur ve `android/key.properties` ayarla
- [ ] iOS için Xcode'da Signing & Capabilities bölümünü ayarla (Team, Bundle ID)
- [ ] `applicationId` kontrol: `com.arrowgrove.app` (veya benzeri)
- [ ] Minimum SDK sürümü: Android API 21+, iOS 12+

## 2. İzinler (Permissions)

- [ ] `android/app/src/main/AndroidManifest.xml`:
  - [ ] `INTERNET` izni (reklam SDK için gerekli)
  - [ ] `VIBRATE` izni (haptik geri bildirim)
  - [ ] Gereksiz izinleri kaldır
- [ ] `ios/Runner/Info.plist`:
  - [ ] `NSAppTransportSecurity` → reklam SDK gereksinimleri
  - [ ] Titreşim için ek izin gerekmez (CoreHaptics)

## 3. Uygulama Mağazası Hazırlığı

- [ ] Uygulama ikonu (`1024×1024` master, `android/app/src/main/res/`, `ios/Runner/Assets.xcassets/`)
- [ ] Splash ekranı (opsiyonel, `flutter_native_splash` paketi)
- [ ] Mağaza ekran görüntüleri (en az 3: menü, oyun, bahçe)
- [ ] Kısa açıklama (80 karakter) ve uzun açıklama (4000 karakter)
- [ ] Gizlilik politikası URL'si (zorunlu)
- [ ] Yaş derecelendirmesi: Reklam içeriyor → PEGI 3 / ESRB E
- [ ] Kategori: Bulmaca (Puzzle)

## 4. Reklam & Satın Alma

- [ ] Google AdMob hesabı oluştur, uygulama ID'si al
- [ ] `google_mobile_ads` paketini ekle, gerçek `AdsService` yazılımını yap
- [ ] Test reklam ID'lerinden gerçek ID'lere geç
- [ ] Google Play Billing / StoreKit entegrasyonu (`in_app_purchase` paketi)
- [ ] Reklamsız paket ve başlangıç paketi ürünlerini mağazada tanımla
- [ ] Sandbox (test) satın alma doğrulaması

## 5. Performans & Kalite

- [ ] `flutter analyze` — sıfır hata, sıfır uyarı
- [ ] `flutter test` — tüm testler yeşil
- [ ] Proguard / R8 kuralları (reklam SDK için `android/app/proguard-rules.pro`)
- [ ] 60 FPS kontrol: profil modunda `flutter run --profile`
- [ ] Bellek sızıntısı kontrolü (DevTools ile)
- [ ] Farklı ekran boyutlarında test (küçük, büyük, tablet)

## 6. Sesler & Titreşim

- [ ] Ses efektleri dosyaları `assets/sounds/` altında (opsiyonel, Faz 7+)
- [ ] `HapticFeedback.lightImpact()` → doğru taş çıkarma
- [ ] `HapticFeedback.heavyImpact()` → yanlış dokunma
- [ ] Ses/titreşim ayarlarının `SaveService` ile senkron çalıştığını doğrula

## 7. Son Doğrulama

- [ ] Temiz kurulumda (`flutter clean && flutter pub get && flutter run`) uygulamanın açıldığını doğrula
- [ ] İlerlemeyi sıfırla → menüden ilk seviyeye geç → 5 seviye oyna → bahçeye git
- [ ] Günlük seviye → farklı gün simülasyonu
- [ ] Geri al ve ipucu butonlarının çalıştığını doğrula
- [ ] 3 canı kaybet → reklam izle → devam et akışı
- [ ] Uygulama arka plana atılıp geri geldiğinde durum korunuyor mu?
