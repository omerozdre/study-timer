# Ders Sayacı

Ders Sayacı, çalışma sürelerini derslere göre takip etmek için geliştirilmiş çevrimdışı bir Flutter uygulamasıdır. Oturum kayıtları ve ayarlar cihazda saklanır.

## Özellikler

- Bir ders seçip serbest çalışmaya başla veya çalışma ve mola sürelerini belirle. Sayacı duraklatabilir, devam ettirebilir ve oturumu kaydedebilirsin.
- Ana sayfada bugünkü toplam çalışma süreni ve derslere göre süreleri gör. Geçmiş ekranında takvimden bir gün seçip o günün oturumlarına bak.
- Ders ekle, adını düzenle veya listeden kaldır. Listeden kaldırılan dersin çalışma kayıtları Geçmiş ekranında kalır.
- Çalışma ve mola için varsayılan süreleri ayarla. İstersen süre bitişlerinde bildirim al.

## Kurulum

Flutter SDK’sı (Dart SDK kısıtı `^3.12.2`) ve bir Android emülatörü veya bağlı Android cihaz gerekir. Komutları proje klasöründe çalıştır.

```sh
flutter pub get
flutter gen-l10n
flutter run
```

## Proje yapısı

Uygulama, özellik bazlı klasörleme ve MVVM mimarisi kullanır. Ekran durumu Provider ve ChangeNotifier ile yönetilir.

- `lib/features/` ana sayfa, ders yönetimi, sayaç, geçmiş ve ayarlar gibi özellikleri içerir.
- `lib/core/` ortak widget’ları, koyu temayı, bildirim altyapısını ve veritabanı kurulumunu içerir.
- `lib/l10n/app_tr.arb` arayüzdeki Türkçe metinleri içerir.

Dersler, çalışma oturumları ve aktif sayaç SQLite’ta, kullanıcı tercihleri SharedPreferences’ta saklanır.
