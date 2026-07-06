# Go Up — Proje İnceleme Raporu

**Tarih:** 6 Temmuz 2026
**Kapsam:** `lib/` altındaki ~180 Dart dosyası, testler, asset'ler ve yapılandırma manuel olarak incelendi.
**Not:** Bu makinede Flutter SDK bulunamadığı için `flutter analyze` çalıştırılamadı; bulgular kod okuması ve URL doğrulama testlerine dayanıyor.

---

## Genel Değerlendirme

Proje, feature-first klasörleme + Riverpod + freezed + go_router ile kurulmuş, katmanları (domain / data / presentation) tutarlı bir Flutter fitness uygulaması. Özellikle **program üretimi ve koçluk motoru çok iyi test edilmiş** (~50 test dosyası, golden testler, determinizm testleri). Mimari iskelet sağlam; sorunlar daha çok **çalışma zamanında kırık olan özellikler, güvenlik açıkları ve ölü/çatallanmış kod** etrafında toplanıyor.

---

## 🔴 Kritik Sorunlar

### 1. Aktif router'da kimlik doğrulama koruması yok (ölü kodda kalmış)

Projede **iki ayrı `routerProvider` var**:

- `lib/core/navigation/app_router.dart` — `redirect` guard'lı, login kontrolü yapan router. **Hiçbir yerden import edilmiyor, ölü kod.**
- `lib/main.dart:41` — uygulamanın gerçekten kullandığı router. **`redirect` yok**; `/main`, `/profile`, `/settings` dahil tüm rotalara giriş yapmadan doğrudan erişilebilir.

Ayrıca `main.dart:42`'deki `ref.watch(authProvider)` her auth state değişiminde (login sırasındaki hata mesajı güncellemesi dahil) **GoRouter'ı sıfırdan yaratıyor** → navigasyon yığını kaybolur. Redirect olmadığı için bu watch'un hiçbir işlevi de yok.

**Öneri:** `app_router.dart`'taki guard'lı router'ı aktif hale getirip `main.dart`'takini silin. Router'ın yeniden yaratılmaması için `refreshListenable` (ör. `GoRouterRefreshStream` veya Riverpod `listen`) kullanın; `ref.watch` ile router yaratmayın.

### 2. Egzersiz görselleri ve animasyonları tamamen kırık (404/403)

`lib/features/exercise_library/data/sources/exercise_image_service.dart` iki URL kalıbı üretiyor, ikisi de canlıda test edildi ve **çalışmıyor**:

- `https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/push_up_0.gif` → **404**. O repodaki gerçek format `exercises/<Egzersiz_Adı>/0.jpg` şeklindedir; `_0.gif` diye dosya yok, isimlendirme de uyuşmuyor (`push_up` değil `Pushups` gibi).
- `https://assets2.lottiefiles.com/packages/lf20_squat.json` → **403**. LottieFiles ID'leri `lf20_` + rastgele hash'tir; egzersiz adından URL türetilemez.

Sonuç: `exercise_detail_screen.dart` içindeki `CachedNetworkImage` ve `Lottie.network` çağrıları **her egzersizde hata widget'ına düşüyor**.

**Öneri:** Ya görselleri yerel asset olarak paketleyin (free-exercise-db MIT lisanslı, indirilebilir) ya da kendi CDN'inizi kurun. Lottie URL'leri manuel olarak gerçek animasyon ID'leriyle doldurulmalı veya bu özellik kaldırılmalı.

### 3. AuthService: düz metin şifre + tehlikeli mantık hataları

`lib/core/auth/auth_service.dart`:

- **Şifre düz metin olarak SharedPreferences'a yazılıyor** (satır 40). Android'de rootlu cihazda/yedeklerde okunabilir. En azından `flutter_secure_storage` + hash (bcrypt/argon2) kullanılmalı.
- **`login()` başarısızsa sessizce `register()` çağırıyor** (satır 53–55): kayıtlı kullanıcı yokken yanlış yazılmış bir e-postayla giriş denemesi, o e-postayla yeni hesap açıyor.
- **`register()` aynı e-posta için eski şifreyi sormadan üzerine yazıyor** (satır 38–40): mevcut hesabın şifresi doğrulama olmadan sıfırlanabiliyor.
- **`logout()` hesabı tamamen siliyor** (satır 59–65): e-posta, şifre ve onboarding bayrağı remove ediliyor. Kullanıcı çıkış yapınca hesabı yok oluyor; tekrar girişte otomatik yeni kayıt oluşuyor ve onboarding baştan başlıyor (antrenman verileri `JsonStore`'da kaldığı için önceki kullanıcının verileri de yeni "hesaba" görünür).

**Öneri:** Logout yalnızca oturum durumunu sıfırlamalı; kimlik bilgisi silme ayrı bir "hesabı sil" akışı olmalı. Login/register akışlarını birbirinden ayırın.

---

## 🟠 Yüksek Öncelikli Sorunlar

### 4. JsonStore: tüm veritabanı tek SharedPreferences anahtarında

`lib/core/data/json_store.dart` bütün koleksiyonları (`workout_sessions`, `workout_set_logs`, `exercises`…) tek bir JSON string'e (`go_up_db`) seri hale getiriyor:

- Her `put()` **tüm veritabanını** yeniden encode edip yazıyor. `completeExerciseSets` bir egzersizde 4 set kaydederken DB'yi 4 kez baştan yazıyor; set log'ları biriktikçe her yazma doğrusal olarak yavaşlar.
- `_loadFromPrefs` parse hatasında `catch (_) { return {}; }` yapıyor (satır 27): veri bozulursa **kullanıcının tüm geçmişi sessizce sıfırlanır** — ne log ne uyarı var.
- Şema versiyonu/migration mekanizması yok.
- Eşzamanlı read-modify-write çağrıları birbirinin yazdığını ezebilir (kilit yok).

**Öneri:** Bu veri hacmi ve büyüme profili için `drift` (SQLite) veya `hive/isar` gibi gerçek bir yerel veritabanına geçin. (`WorkoutRepositoryImpl({dynamic isar})` kalıntısına bakılırsa Isar zaten denenmiş.) Kısa vadede en azından bozuk veri durumunda yedek alıp kullanıcıyı bilgilendirin.

### 5. Egzersiz verisi "bir kez seed edilir, bir daha güncellenmez"

`exercise_repository_io.dart:33`'teki `_seedIfNeeded`, `count > 0` ise asset'ten yüklemeyi atlıyor. Yani `assets/exercises.json`'da (100 egzersiz, 87 KB) yapılacak her düzeltme/ekleme, **uygulamayı güncelleyen mevcut kullanıcılara asla ulaşmaz**. Ayrıca zaten asset olarak paketlenen 87 KB'lık veri SharedPreferences'a kopyalanarak 4. maddedeki tek-anahtar sorununu büyütüyor.

**Öneri:** Seed verisine `dataVersion` alanı ekleyin ve sürüm değiştiğinde yeniden seed edin — ya da salt-okunur egzersiz kataloğunu hiç JsonStore'a kopyalamayıp doğrudan asset'ten okuyun (repository'de zaten bellek cache'i var).

### 6. Görselleştirme mimarisi çatallanmış durumda

Aynı işi yapan **iki paralel sistem** var:

| | `features/movement_engine` | `features/workout/presentation` |
|---|---|---|
| Poz verisi | `keyframe_database.dart` (39 KB, 12 eklem) | `exercise_pose_database.dart` (37 KB, 5 nokta) |
| Çizim | `skeleton_painter.dart` | `renderers/` (png/webp/skeleton) + `skeleton_preview.dart` |

Ek olarak:

- İki farklı `SilhouettePainter` dosyası var (`painters/` ve `widgets/` altında, içerikleri farklı) ve **ikisi de hiçbir yerden import edilmiyor** — ölü kod.
- `webp_renderer.dart` var ama projede tek bir WebP asset yok.
- PNG pipeline'ı kurulmuş ama `assets/exercises/images/` altında **100 egzersizden yalnızca 1'inin** görseli var (`ex_legs_001.png`) ve o da **1.1 MB** — optimize edilmemiş.

**Öneri:** Tek bir poz/çizim sistemine karar verin (12 eklemli keyframe sistemi daha yetenekli görünüyor), diğerini ve ölü painter'ları silin. PNG kullanılacaksa görselleri toplu üretin ve sıkıştırın (WebP'ye çevrilirse ~50–100 KB/adet beklenir).

---

## 🟡 Orta Öncelikli Sorunlar

7. **Ölü kod temizliği:** `core/navigation/app_router.dart`, iki `silhouette_painter.dart`, `InMemoryHistoryRepository` (lib içinde hiç kullanılmıyor), `WorkoutRepositoryImpl({dynamic isar})` parametresi.

8. **Debug ekranı üretim router'ında:** `/debug/program` rotası (`main.dart:63`) `kDebugMode` kontrolü olmadan kayıtlı. Release build'de de erişilebilir. `if (kDebugMode)` ile sarın veya rotayı debug flavor'a taşıyın.

9. **`completeSet` ID üretimi ve performansı:** `millisecondsSinceEpoch` + çakışmada `id++` döngüsü (satır 30–33) çalışıyor ama her set için tüm store'u okuyup yazıyor. Gerçek veritabanına geçince otomatik artan ID ile bu kod sadeleşir.

10. **Tek tema:** `MaterialApp.router` yalnızca `AppTheme.lightTheme` alıyor; `darkTheme` ve `themeMode` tanımlı değil. Sistem karanlık moddayken uygulama beyaz kalır.

11. **Metinlerde ASCII'leştirilmiş Türkçe:** "Antrenman bulunamadi", "Giris basarisiz", "Bu email zaten kayitli" gibi metinler ı/ş/ğ olmadan yazılmış ve kodun içine gömülü. `intl` zaten bağımlılıklarda — ARB tabanlı `flutter_localizations` kurup metinleri tek yerde toplamak hem doğru Türkçe hem ileride çoklu dil imkânı sağlar.

12. **README varsayılan şablon:** Proje hakkında hiçbir bilgi yok. Kurulum, mimari kararlar (neden iki poz sistemi var gibi soruların cevabı), `build_runner` komutu vb. yazılmalı. `docs/` klasörü de boş.

13. **Bağımlılıklar geride:** `flutter_riverpod 2.5` (3.x mevcut), `go_router 13` (16+), `freezed 2.4` (3.x), `intl 0.19`. Acil değil ama go_router 13→16 arası kırıcı değişiklikler birikiyor; ne kadar beklenirse geçiş o kadar pahalılaşır.

---

## ✅ Güçlü Yanlar

- **Test kültürü ciddi:** program üretimi, koçluk evaluatörleri, replacement yaşam döngüsü, determinizm snapshot'ları ve golden testler dahil ~50 test dosyası. Bu, bir hobi projesinin çok üstünde bir seviye.
- **Katmanlı mimari tutarlı:** domain/data/presentation ayrımı, repository arayüzleri ve `_impl → _io` export shim'leri (platform ayrımı için) düzgün kurgulanmış.
- **Koçluk motoru tasarımı** (evaluator + aggregator + cooldown) genişlemeye açık, temiz bir kural motoru.
- freezed ile immutable modeller, `analysis_options.yaml`'da ek lint kuralları, `avoid_print` uyumu (lib'de hiç `print` yok).

---

## Önerilen Yol Haritası

| Sıra | İş | Etki |
|---|---|---|
| 1 | Guard'lı router'ı aktifleştir, `main.dart`'taki kopyayı sil | Güvenlik + navigasyon kararlılığı |
| 2 | AuthService'i düzelt (secure storage, logout ≠ hesap silme, login ≠ register) | Güvenlik + veri kaybı önleme |
| 3 | Kırık görsel/Lottie URL'lerini yerel asset'lerle değiştir | Kullanıcının gördüğü en bariz hata |
| 4 | JsonStore'u drift/isar ile değiştir + seed versiyonlama | Performans + veri güvenliği |
| 5 | Görselleştirme sistemini tekilleştir, ölü kodu sil | Bakım maliyeti |
| 6 | Dark theme, l10n, README, bağımlılık güncellemeleri | Cila |
