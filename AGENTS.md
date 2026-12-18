# Ders Sayacı

Flutter ve Dart ile yazılmış, çevrimdışı çalışan ders sayacı. Özellik bazlı klasörleme, MVVM ve Provider + ChangeNotifier kullan.

## Mimari ve dosya yerleşimi

- `lib/features/<özellik>/views/` ekranları ve özelliğe ait widget’ları içerir. Görünüm, durumu gösterir ve kullanıcı eylemlerini ViewModel’e iletir.
- `viewmodels/` ekran durumunu ve kullanıcı eylemlerini yönetir. SQLite, SharedPreferences ve platform eklentilerine repository veya servis üzerinden eriş.
- `models/` veri modellerini ve ekrandan bağımsız iş kurallarını içerir. Sayaç hesaplarını widget’lara taşımadan geliştir.
- `repositories/` veri erişimini yönetir. Dersler, oturumlar ve aktif sayaç SQLite’ta, basit kullanıcı ayarları SharedPreferences’ta kalır.
- `lib/core/` birden fazla özelliğin kullandığı altyapı ve widget’ları içerir. Renkleri, tema yapılandırmasını ve ortak tipografiyi `lib/core/theme/` altında tut. Uygulama şu anda yalnızca koyu tema kullanır.
- Kullanıcıya görünen metinleri `lib/l10n/app_tr.arb` içinde tut ve ekranda `context.l10n` ile kullan. `lib/l10n/generated/` altındaki Flutter çıktısını elle düzenleme.
- Dar ekran, yatay kullanım, tablet ve büyük yazı ayarını göz önünde bulundur. İlgisiz dosyalara dokunmadan mevcut yapıları yeniden kullan ve yalnızca ihtiyaç duyulan soyutlamaları ekle.

## Çalışma şekli

- Kullanıcının verdiği görevi tamamla ve orada dur. Manuel doğrulamayı ve derlemeyi kullanıcı yapar.
- Kullanıcı o görevde açıkça istemedikçe test yazma veya çalıştırma, APK ya da başka bir derleme çıktısı üretme ve bunlar için izin isteme.
