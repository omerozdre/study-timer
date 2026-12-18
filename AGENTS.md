# Ders Sayacı (`study_timer`)

Ders Sayacı, Flutter ve Dart ile geliştirilen, çevrimdışı çalışan bir ders sayacı uygulamasıdır. Kod özellik bazında düzenlenir. Ekran durumu MVVM yapısında `Provider` ve `ChangeNotifier` ile yönetilir.

## Mimari ve dosya yerleşimi

- `lib/main.dart` uygulamayı başlatır, bağımlılıkları hazırlar ve kök `Provider` kurulumunu yapar. `lib/app.dart` uygulama temasını ve ana gezinmeyi yapılandırır.
- `lib/features/<özellik>/views/` ekranları ve özelliğe ait widget’ları içerir. Görünüm durumu gösterir ve kullanıcı eylemlerini ViewModel’e iletir.
- Özellik içindeki `viewmodels/` klasörü ekran durumunu ve kullanıcı eylemlerini yönetir. Veri kaynaklarına ve platform eklentilerine repository veya servis üzerinden eriş.
- `models/` veri modellerini ve arayüzden bağımsız iş kurallarını içerir. Sayaç ve süre hesaplarını bu katmanda tut.
- `repositories/` veri erişimini yönetir. Dersler, çalışma oturumları ve aktif sayaç durumu SQLite’ta, basit kullanıcı ayarları SharedPreferences’ta saklanır.
- `lib/core/` birden fazla özelliğin kullandığı altyapıyı, servisleri ve widget’ları içerir.

## Veri koruma

- Bir dersi listeden kaldırırken ders kaydını kaldırılmış olarak işaretle. Mevcut çalışma oturumları Geçmiş ekranında görünmeye devam etmeli.
- Sayaç davranışını değiştirirken aktif sayaç durumunun SQLite’a kaydedilmesini ve uygulama yeniden açıldığında geri yüklenmesini koru.
- SQLite şeması değiştiğinde `lib/core/database/app_database.dart` içinde veritabanı sürümünü artır. Yeni kurulumlar için `onCreate` akışını güncelle ve `onUpgrade` içinde mevcut kullanıcı verisini koruyan bir geçiş ekle.

## Değişiklik kuralları

- Değişikliği istenen kapsamda tut. Mevcut bileşenleri ve yardımcıları yeniden kullan. Görev için gereken soyutlamaları ekle.
- Dar ekran, yatay kullanım, tablet ve büyütülmüş sistem yazısıyla yerleşimi gözet. Metin ve kontrollerin taşmadan okunabilmesini ve kullanılabilmesini sağla.
- Mevcut `ResponsiveBody` sarmalayıcılarını koru.
- Renk, tipografi ve tema yapılandırmasını `lib/core/theme/` altında tut. Uygulama koyu tema kullanır. Widget’larda mevcut tema değerlerini kullan.
- Kullanıcıya görünen metinleri `lib/l10n/app_tr.arb` içinde tut ve arayüzde `context.l10n` ile oku. Üretilen `lib/l10n/generated/` dosyalarını elle düzenleme veya Git’e ekleme.
- Gizli anahtarları, imzalama dosyalarını, `android/local.properties` gibi makineye özgü ayarları ve derleme çıktılarını Git’e ekleme.

## Geliştirme komutları

| Amaç | Komut |
| --- | --- |
| Bağımlılıkları yükleme | `flutter pub get` |
| Yerelleştirme dosyalarını üretme | `flutter gen-l10n` |
| Değişen Dart dosyalarını biçimlendirme | `dart format <dosyalar>` |
| Statik analiz | `dart analyze` |
| Testleri çalıştırma | `flutter test` |

## Doğrulama ve derleme

- `app_tr.arb` değiştiğinde `flutter gen-l10n` çalıştır.
- Dart kodu değiştiğinde değişen Dart dosyalarını `dart format` ile biçimlendir ve `dart analyze` çalıştır. `analysis_options.yaml` kurallarına uy.
- Sayaç, süre hesaplama, oturum kaydı veya SQLite veri geçişi davranışı değiştiğinde ilgili testleri çalıştır. Mevcut testler değişen davranışı kapsamıyorsa test ekle veya güncelle. Diğer değişikliklerde test kapsamını değişikliğin etkisine göre belirle.
- Doğrulayamadığın davranışları görev sonucunda belirt. Cihazda manuel doğrulamayı ve platform derlemelerini proje sahibi yapar.
