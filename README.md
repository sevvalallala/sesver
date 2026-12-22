# SesVer

**Her sesin kendi zamanı var.**

SesVer, Türkçe konuşma pratiği ve günlük iletişim için geliştirilen bir Flutter bitirme projesi prototipidir. Kullanıcı kendi hızında çalışabilir, yakınından destek alabilir veya doğrudan resimli iletişim kartlarını açabilir. Uygulama tıbbi tanı koymaz, tedavi önermez ve konuşma akıcılığını değerlendirmez.

[Karşılama](docs/screenshots/intro.png) · [Ana sayfa](docs/screenshots/home.png) · [Benim Sesim](docs/screenshots/board.png) · [Egzersizler](docs/screenshots/catalog.png) · [İlerlemem](docs/screenshots/stats.png) · [Masaüstü](docs/screenshots/desktop.png)

## Kurulum

Proje Flutter 3.32.8 ve Dart 3.8.1 ile geliştirildi. Chrome veya Android 7.0 ve üzeri bir cihaz kullanılabilir. Android derlemesi için Android SDK 36, NDK 29.0.13599879 ve Android Studio ile uyumlu bir JDK gerekir. Android uygulamasının en düşük API düzeyi seslendirme paketi nedeniyle 24'tür.

Proje kökünde aşağıdaki komutları çalıştırın.

```sh
flutter doctor
flutter pub get
flutter devices
```

Windows'ta masaüstü eklentileri için sembolik bağlantı hatası alırsanız aşağıdaki satırı PowerShell oturumunda bir kez çalıştırıp aynı terminalde devam edin. Bu geçici ayar yalnızca Windows masaüstü hedefini devre dışı bırakır.

```powershell
$env:FLUTTER_WINDOWS = 'false'
flutter pub get
```

### Chrome

```sh
flutter run -d chrome --web-port=7357
```

Kalıcı bir tarayıcı profiliyle çalışmak için aşağıdaki komutu kullanıp aynı Chrome profilinde her seferinde `http://localhost:7357` adresini açabilirsiniz.

```sh
flutter run -d web-server --web-port=7357
```

Mikrofon için localhost veya HTTPS kullanın. Derlenmiş web uygulamasını bir HTTP sunucusu üzerinden sunun. Masaüstünde uygulama 560 mantıksal piksel genişlikle ortalanır.

### Android

USB hata ayıklaması açık bir cihaz bağlayın veya bir emülatör başlatın. Tek cihaz bağlıysa `flutter run` komutunu kullanabilirsiniz. Birden fazla hedef listeleniyorsa `flutter run -d CIHAZ_KIMLIGI` komutunda kimliği `flutter devices` çıktısından alın.

## İlk kullanım ve özellikler

- **Hızlı iletişim** için tanıtım veya giriş ekranındaki **Benim Sesim** düğmesine dokunun. Misafir profili de bu cihazda saklanır.
- **Kayıt Ol** ekranında bir takma ad seçin. Profil simgesi, çalışma hedefleri, aile desteği, günlük süre, seviye, metin boyutu ve sesli yönergeler sonradan değiştirilebilir.
- **Konuşma Pratiği** içinde üç düzeyde toplam 12 metin, 20 konu, 10 yerel sahne, 10 yarım hikâye ve isteğe bağlı ritim bulunur. Kayıt gerekmez. Çalışma sonunda beş seçenekle rahatlığınızı belirtebilirsiniz.
- **Dil ve Kelime Egzersizleri** 43 nesnelik kütüphaneden yararlanır. Adlandırma, dinleyip bulma, eksik harf, cümle kurma, anlam eşleştirme, kategori ve yönerge çalışmaları içerir. İpucu alabilir, ara verebilir ve soruları atlayabilirsiniz.
- **Günlük Yaşam Senaryoları** kafe, market, hastane, telefon, tanışma ve yol tarifi için üçer adımlık diyaloglar içerir. İlk seçim sonraki soruyu belirler. Serbest yanıtla ilerlerseniz ilk dal izlenir. Ses işlenmez. Yararlı yanıtlar karta dönüştürülebilir.
- **Kendi Dünyam** bölümünde cihazdan fotoğraf seçin. Ad ve kategori ekleyin. Kartı tanıma çalışmasında ve **Benim Sesim → Kartlarım** altında kullanabilirsiniz.
- **Benim Sesim** içinde 43 hazır cümle, favoriler, serbest metin, simgelerle cümle kurma, özel kartlar, hız ayarı, tekrar ve durdurma bulunur.
- **İlerlemem** tamamlanan çalışmaların süresini, son yedi günü, çalışılan kelimeleri, ipuçlarını, rahatlık seçimlerini ve saklanan sesleri gösterir. **Tamamla** düğmesi geçmişe ekler. Ara verilen süre sayılmaz.
- **Profil** ekranından yüksek karşıtlık, azaltılmış hareket, metin boyutu, yerel hedef bildirimi ve ses tercihlerini ayarlayabilirsiniz. Hedef bildirimi uygulama açıkken gösterilir.

## Proje yapısı

| Konum | Sorumluluk |
| --- | --- |
| `lib/main.dart` | Başlatma, Türkçe yerelleştirme, Provider ve ekran genişliği |
| `lib/features/access.dart` | Tanıtım, erişim, kişiselleştirme ve profil |
| `lib/features/dashboard.dart` | Sekmeler, ana sayfa, katalog, haftalık grafik ve geçmiş |
| `lib/features/practice.dart` | Çalışma akışları, senaryolar, ritim ve öz değerlendirme |
| `lib/features/board.dart` | İletişim panosu ve kişisel fotoğraf kartları |
| `lib/models/` | Türkçe içerikler, nesneler, etkinlikler ve diyaloglar |
| `lib/services/` | Öneriler, seslendirme, kayıt, oynatma ve platforma özgü dosya işlemleri |
| `lib/repositories/local.dart` | Profil ayrımı, kalıcı durum ve Hive işlemleri |
| `lib/widgets/` | Tema, ortak bileşenler, logo ve vektör çizimleri |
| `test/widget_test.dart` | Birim ve arayüz testleri |

Öneri servisi hedefleri, ses tercihini, seviyeyi, son çalışma tarihini, ipuçlarını, nesnel sorulardaki hataları ve kullanıcının kendi değerlendirmesini dikkate alır. En son yapılan etkinliğe daha düşük öncelik verir. Zorlanılan içerikleri yeni sorularla dönüşümlü sunar. Öneriler tanı anlamına gelmez.

## Yerel veriler ve gizlilik

Hive, Android'de uygulama alanını, web'de tarayıcının IndexedDB deposunu kullanır. Kullanıcı profilleri şifresiz ve şifrelenmemiş yerel demo kayıtlarıdır. Cihaza erişebilen kişiler profilleri değiştirebilir. Gerçek ad veya sağlık bilgisi girmeyin. Sunucu hesabı, bulut eşitlemesi, reklam veya konuşma tanıma servisi yoktur.

Mikrofon izni yalnızca kayıt başlatılırken istenir. Kaydı durdurduktan sonra dinleyebilir, silebilir veya **Sakla** ile kalıcı hale getirebilirsiniz. Sonraki adıma geçmeden önce saklayın. Fotoğraflar ve saklanan WAV kayıtları ikili veri olarak tutulur. Web'deki geçici kayıt adresi okunduktan sonra bırakılır. Android'de uygulama yedeklemesi kapalıdır.

Bir kaydı **İlerlemem** bölümünden silebilirsiniz. **Profil → Tüm yerel verileri sil** onaydan sonra tüm profilleri, geçmişi ve saklanan medya verilerini temizler. Fotoğraf arşivindeki asıl dosya korunur.

## Sınırlar

- Seslendirme, işletim sisteminin veya tarayıcının yerel olarak bildirdiği Türkçe bir sese bağlıdır. Yalnızca ağ üzerinden çalışan sesler kullanılmaz. Türkçe ses bulunmadığında görsel kartlar ve Dinle ve Bul içindeki **Kelimeyi göster** seçeneği kullanılabilir.
- Tarayıcı profili, adres veya port değişirse önceki veriler görünmeyebilir. Gizli pencereyi kapatmak, site verilerini temizlemek veya uygulamayı kaldırmak veri kaybına yol açabilir. Uzun WAV kayıtları depolama ve belleği tüketebilir.
- Cümle oluşturma yalnızca içerik kütüphanesinde kayıtlı dizilişleri kabul eder. Serbest konuşma ve kayıtlar puanlanmaz.
- Android hata ayıklama APK'sı geliştirme ve deneme amaçlıdır. Mağaza dağıtımı için imzalama ayarları hazırlanmamıştır.

## Kontrol ve derleme

```sh
dart format lib test
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
flutter build apk --debug
```

Web çıktısı `build/web/`, Android deneme paketi `build/app/outputs/flutter-apk/app-debug.apk` altındadır. Testler geçici Hive depoları kullanır. 360×800, 390×844 ve 412×915 boyutlarında gezinme, yerel profil ayrımı, öneriler, cevap denetimi, kayıt almadan tamamlama, senaryo dalları ve kart işlemleri test kapsamındadır.

### Doğrulanan akışlar

Flutter 3.32.8 ile statik analiz temiz sonuç verdi ve 13 otomatik test geçti. Erişilebilirlik testi, simge düğmelerinin ekran okuyucuya ad ve dokunma eylemi ilettiğini denetler.

| Ortam | Gözlem |
| --- | --- |
| Android 16, API 36, Pixel 6a emülatörü | Mikrofon izni reddedildiğinde çalışma açık kaldı. Tek seferlik izinle kayıt alındı ve saklandı. Güncellenen APK açıldığında kayıt ve geçmiş korundu. Android ses sisteminde 24 kHz oynatma etkinliği doğrulandı. Kayıt durdurulup onayla silindi. |
| Android fotoğraf seçici | Test görseli olarak SesVer logosu seçildi. Kart oluşturuldu, tanıma çalışmasında ipucu denendi, kategori değiştirildi. Yeniden açılışta kart Benim Sesim içinde görüntülendi ve onayla silindi. |
| Android seslendirme ve TalkBack 16 | “Su istiyorum.” kartı yerel Türkçe sesle Android ses motorunu çalıştırdı. TalkBack açıkken ana sayfadan iletişim panosuna geçiş, odak hareketi ve erişilebilirlik ses çıkışı doğrulandı. |
| Windows ve Chrome | Fiziksel mikrofonla kısa WAV kaydında sıfırdan farklı sinyal ölçüldü. Bu kayıt saklanmadı. Ayrı bir sanal mikrofon testinde kaydın sayfa yenilemesi sonrasında korunduğu görüldü. Chrome yerel Türkçe ses sunmadığında uyarı ve görsel kullanım denendi. |
| Windows ve Edge | “Su istiyorum.” cümlesinde yerel Microsoft Tolga sesinin başlama ve bitiş olayları doğrulandı. |

[TalkBack odağı](docs/screenshots/talkback.png) · [Fotoğraflı kart](docs/screenshots/photo-card.png) · [Chrome ses uyarısı](docs/screenshots/voice-unavailable.png)

**Bilgisayarda Türkçe ses denemesi** için `flutter run -d edge --web-port=7357` komutunu kullanabilirsiniz. Seslerin görünürlüğü tarayıcıya ve işletim sistemine göre değişebilir. Tarayıcılardaki profiller birbirinden bağımsızdır.

Fiziksel bir Android telefon bağlı olmadığı için telefonun mikrofonu ve hoparlörü ayrıca doğrulanamadı. Ses çıkışı kontrolleri sistemin oynatma ve sentez olaylarına dayanır. Telaffuz, anlaşılabilirlik, ses düzeyi ve gerçek kullanıcı deneyimi için dinleyiciyle saha testi gerekir.