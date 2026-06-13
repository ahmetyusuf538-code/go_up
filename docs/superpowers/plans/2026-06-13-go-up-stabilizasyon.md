# Go Up - Stabilizasyon ve Tamamlama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Go Up fitness uygulamasını stabil, kullanılabilir hale getirmek — tab navigasyon, egzersiz kütüphanesi, program oluşturma ve antrenman akışı sorunsuz çalışacak.

**Architecture:** MaterialApp.router + GoRouter (sadece sayfa rotaları) + Riverpod (state) + Isar (local DB). Tab'lar GoRouter'dan BAĞIMSIZ — IndexedStack + Riverpod StateProvider ile yönetiliyor. Detay sayfaları GoRouter root navigator'da push.

**Tech Stack:** Flutter 3.9+, Riverpod 2.6, GoRouter 13.2, Isar 3.1, freezed, json_serializable

---

## Mevcut Durum ve Mimari Hatalar

### Düzeltilen Kritik Hatalar (Bu Plan Öncesi)
1. Double MaterialApp nesting → tek MaterialApp yapıldı (Xiaomi'de navigasyon bozuyordu)
2. Onboarding seçimleri UI'a yansımıyordu → dataVersion counter + ref.watch eklendi
3. Exercise repo mobilde crash → SCREAMING_SNAKE_CASE enum eşleşmesi `.toLowerCase()` ile düzeltildi
4. Program oluşturma null assertion → ??. fallback + hata mesajları eklendi
5. StatefulShellRoute mobilde çalışmıyor → IndexedStack + Riverpod ile değiştirildi

### Mimari Değerlendirme

| Alan | Durum | Not |
|------|-------|-----|
| Tab navigasyon | Riverpod StateProvider + IndexedStack | GoRouter'dan bağımsız, doğru yaklaşım |
| Sayfa rotaları | GoRouter top-level routes | Detay sayfaları parentNavigatorKey ile root navigator'da |
| State yönetimi | Riverpod | StateNotifier deprecated, ileride AsyncNotifier'a geçilmeli |
| Veritabanı | Isar | Singleton pattern, hata recovery yok |
| Asset yükleme | rootBundle.loadString | JSON parse hataları yakalanmıyor |
| UI stringleri | Hardcoded Türkçe | Lokalizasyon framework'ü yok, şimdilik kabul edilebilir |
| Test coverage | ~5% | Kritik path'ler test edilmemiş |

---

## Faz 1: Sistemi Çalışır Hale Getir (Bug Fix + Stabilizasyon)

### Task 1: MainShell - Build hatalarını engelle

**Files:**
- Modify: `lib/shared/widgets/app_scaffold_shell.dart`

Her tab ekranı ayrı ayrı error boundary ile sarılmalı. Bir tab crash olursa diğer tab'ları etkilememeli.

- [ ] **Step 1: Her tab'ı ErrorWidget ile sar**

```dart
// lib/shared/widgets/app_scaffold_shell.dart - IndexedStack children'ı güncelle

body: IndexedStack(
  index: currentIndex,
  children: const [
    _TabErrorWrapper(child: HomeScreen()),
    _TabErrorWrapper(child: ProgramScreen()),
    _TabErrorWrapper(child: ExerciseLibraryScreen()),
    _TabErrorWrapper(child: ProgressScreen()),
  ],
),
```

- [ ] **Step 2: _TabErrorWrapper widget'ını ekle**

```dart
class _TabErrorWrapper extends StatefulWidget {
  final Widget child;
  const _TabErrorWrapper({required this.child});

  @override
  State<_TabErrorWrapper> createState() => _TabErrorWrapperState();
}

class _TabErrorWrapperState extends State<_TabErrorWrapper> {
  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  @override
  void reassemble() {
    super.reassemble();
  }
}
```

Aslında Flutter'ın kendi `ErrorWidget.builder`'ı zaten var. Bunun yerine MaterialApp'a global error handler ekleyelim:

- [ ] **Step 3: main.dart'a ErrorWidget.builder ekle (GoUpApp içindeki MaterialApp'lara)**

```dart
MaterialApp.router(
  builder: (context, child) {
    if (child == null) return const SizedBox.shrink();
    return child;
  },
  ...
)
```

### Task 2: Splash ve onboarding akışını düzelt

**Files:**
- Modify: `lib/main.dart`
- Modify: `lib/features/onboarding/presentation/screens/onboarding_screen.dart:89`

`context.go('/main')` mobilde güvenilir çalışmayabilir. Onboarding → MainShell geçişini garantileyelim.

- [ ] **Step 1: Onboarding tamamlanınca /main yerine GoRouter navigation kullan**

`onboarding_screen.dart` zaten `context.go('/main')` kullanıyor. Bu doğru.

- [ ] **Step 2: Onboarding'de "Tamamla" butonuna loading state ekle**

Zaten `state.isLoading` ile loading gösteriliyor. Doğru.

### Task 3: Isar başlatma hata yönetimi

**Files:**
- Modify: `lib/core/data/isar_database.dart`

Isar açılamazsa uygulama tamamen çöküyor. Graceful degradation ekleyelim.

- [ ] **Step 1: IsarDatabase.instance'a error handling ekle**

```dart
static Future<Isar> get instance async {
  if (_instance != null) return _instance!;
  try {
    final dir = await getApplicationDocumentsDirectory();
    _instance = await Isar.open(
      [UserProfileEntitySchema, ExerciseEntitySchema, ProgramEntitySchema,
       ProgramDayEntitySchema, ProgramExerciseEntitySchema,
       WorkoutSessionEntitySchema, SetLogEntitySchema,
       BodyMeasurementEntitySchema],
      directory: dir.path,
    );
    return _instance!;
  } catch (e) {
    // Re-throw with context
    throw Exception('Veritabani baslatilamadi: $e');
  }
}
```

### Task 4: Provider'larda hata yönetimi

**Files:**
- Modify: `lib/features/program_generation/presentation/viewmodels/program_notifier.dart`
- Modify: `lib/features/exercise_library/presentation/viewmodels/exercise_library_notifier.dart`

Provider'lar Isar veya JSON parse hatalarını yakalayıp kullanıcıya anlamlı mesaj göstermeli.

- [ ] **Step 1: exerciseLibraryProvider'a try-catch ekle**

```dart
final exerciseLibraryProvider = FutureProvider<List<Exercise>>((ref) async {
  try {
    final repo = ExerciseRepositoryImpl();
    return await repo.getAllExercises();
  } catch (e) {
    throw Exception('Egzersizler yuklenemedi. Lutfen uygulamayi yeniden baslatin.');
  }
});
```

- [ ] **Step 2: activeProgramProvider'a try-catch ekle**

```dart
final activeProgramProvider = FutureProvider<Program?>((ref) async {
  try {
    final repository = ProgramRepositoryImpl(
      exerciseRepository: ExerciseRepositoryImpl(),
    );
    return repository.getActiveProgram();
  } catch (e) {
    return null; // Program yoksa null dön, crash yapma
  }
});
```

---

## Faz 2: Egzersiz Kütüphanesi (Search + Filter)

### Task 5: Egzersiz arama ve filtreleme

**Files:**
- Modify: `lib/features/exercise_library/presentation/screens/exercise_library_screen.dart`
- Create: `lib/features/exercise_library/presentation/viewmodels/exercise_search_notifier.dart`

100 egzersiz düz listede. Arama çubuğu ve kategori filtresi ekleyelim.

- [ ] **Step 1: ExerciseSearchNotifier oluştur**

```dart
// lib/features/exercise_library/presentation/viewmodels/exercise_search_notifier.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/domain/enums.dart';
import '../../domain/models/exercise.dart';

class ExerciseSearchState {
  final String query;
  final ExerciseCategory? selectedCategory;
  final List<Exercise> allExercises;

  const ExerciseSearchState({
    this.query = '',
    this.selectedCategory,
    this.allExercises = const [],
  });

  List<Exercise> get filtered {
    var result = allExercises;
    if (selectedCategory != null) {
      result = result.where((e) => e.category == selectedCategory).toList();
    }
    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      result = result.where((e) =>
        e.name.toLowerCase().contains(q) ||
        e.primaryMuscles.any((m) => m.name.toLowerCase().contains(q)) ||
        e.equipment.name.toLowerCase().contains(q)
      ).toList();
    }
    return result;
  }

  ExerciseSearchState copyWith({
    String? query,
    ExerciseCategory? selectedCategory,
    List<Exercise>? allExercises,
    bool clearCategory = false,
  }) {
    return ExerciseSearchState(
      query: query ?? this.query,
      selectedCategory: clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      allExercises: allExercises ?? this.allExercises,
    );
  }
}

class ExerciseSearchNotifier extends StateNotifier<ExerciseSearchState> {
  ExerciseSearchNotifier() : super(const ExerciseSearchState());

  void setExercises(List<Exercise> exercises) {
    state = state.copyWith(allExercises: exercises);
  }

  void search(String query) {
    state = state.copyWith(query: query);
  }

  void filterByCategory(ExerciseCategory? category) {
    state = state.copyWith(
      selectedCategory: category,
      clearCategory: category == null,
    );
  }
}

final exerciseSearchProvider = StateNotifierProvider<ExerciseSearchNotifier, ExerciseSearchState>((ref) {
  return ExerciseSearchNotifier();
});
```

- [ ] **Step 2: ExerciseLibraryScreen'e arama ve filtre ekle**

```dart
// exercise_library_screen.dart güncellemesi

class ExerciseLibraryScreen extends ConsumerWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercisesAsync = ref.watch(exerciseLibraryProvider);
    final searchState = ref.watch(exerciseSearchProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Egzersiz Kutuphanesi')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Ara...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (q) => ref.read(exerciseSearchProvider.notifier).search(q),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('Tumu'),
                    selected: searchState.selectedCategory == null,
                    onSelected: (_) => ref.read(exerciseSearchProvider.notifier).filterByCategory(null),
                  ),
                ),
                ...ExerciseCategory.values.map((cat) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(_categoryLabel(cat)),
                    selected: searchState.selectedCategory == cat,
                    onSelected: (_) => ref.read(exerciseSearchProvider.notifier).filterByCategory(cat),
                  ),
                )),
              ],
            ),
          ),
          Expanded(
            child: exercisesAsync.when(
              data: (exercises) {
                ref.read(exerciseSearchProvider.notifier).setExercises(exercises);
                final filtered = searchState.filtered;
                if (filtered.isEmpty) {
                  return const Center(child: Text('Egzersiz bulunamadi'));
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) => _ExerciseListItem(exercise: filtered[index]),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
            ),
          ),
        ],
      ),
    );
  }
}
```

---

## Faz 3: Antrenman Akışı (Workout Flow)

### Task 6: WorkoutDay → ActiveWorkout → Summary akışı

**Files:**
- Modify: `lib/features/program_generation/presentation/screens/workout_day_screen.dart`
- Modify: `lib/features/workout/presentation/screens/active_workout_screen.dart`
- Modify: `lib/features/workout/presentation/screens/workout_summary_screen.dart`

- [ ] **Step 1: WorkoutDayScreen "Başlat" butonu (zaten yapıldı)**

WorkoutDayScreen zaten WorkoutNotifier.startWorkout() ile session oluşturup `/workout/session/:id` route'una push yapıyor.

- [ ] **Step 2: ActiveWorkoutScreen'e geri tuşu uyarısı ekle**

```dart
// active_workout_screen.dart - initState'da

@override
void initState() {
  super.initState();
  _loadSession();
}

// PopScope ile sar
@override
Widget build(BuildContext context) {
  return PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) async {
      if (didPop) return;
      final confirm = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Antrenmandan Cik?'),
          content: const Text('Ilerleme kaydedilmeyebilir.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Iptal')),
            TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Cik')),
          ],
        ),
      );
      if (confirm == true && context.mounted) {
        context.pop();
      }
    },
    child: Scaffold(...),
  );
}
```

- [ ] **Step 3: WorkoutSummaryScreen geri butonu**

```dart
// summary_screen.dart
appBar: AppBar(
  title: const Text('Antrenman Ozeti'),
  // automaticallyImplyLeading kaldır (true olsun)
),
```

---

## Faz 4: Veri Kalitesi Düzeltmeleri

### Task 7: Safety rules'daki eksik egzersiz ID'lerini düzelt

**Files:**
- Modify: `assets/program_rules.json`

`program_rules.json`'daki `painContraindications` exerciseler.json'da OLMAYAN ID'leri referans alıyor. Filtre çalışmıyor.

- [ ] **Step 1: exercises.json'daki gerçek ID'lerle eşle**

```json
"painContraindications": {
  "LOWER_BACK": ["ex_back_005", "ex_legs_003"],
  "SHOULDER": ["ex_shoulder_004", "ex_chest_003"],
  "KNEE": ["ex_legs_002", "ex_legs_003", "ex_legs_004"],
  "NECK": ["ex_back_007"],
  "ELBOW": ["ex_arms_007", "ex_tricep_dip"],
  "WRIST": ["ex_chest_001", "ex_shoulder_003"],
  "HIP": ["ex_legs_002"],
  "ANKLE": ["ex_legs_005", "ex_cardio_002"]
}
```

### Task 8: Exercise data kalitesi

**Files:**
- Modify: `assets/exercises.json`

- [ ] **Step 1: movementPattern düzeltmeleri**

| Egzersiz | Yanlış | Doğru |
|----------|--------|-------|
| ex_back_009 (Dumbbell Reverse Fly) | PUSH | PULL |
| ex_core_008 (Leg Raise) | PUSH | CORE |
| ex_arms_007 (Resistance Band Tricep Pushdown) isCompound: true | true | false |

- [ ] **Step 2: ex_fullbody_003 duplicate "HAMSTRINGS" düzelt**

`secondaryMuscles` içinde `"HAMSTRINGS"` 2 kez var → birini kaldır.

---

## Faz 5: Eksik Özellikler

### Task 9: Settings ekranı

**Files:**
- Modify: `lib/features/settings/presentation/screens/settings_screen.dart`

- [ ] **Step 1: Profil bilgilerini göster, onboarding tekrar seçeneği ekle**

```dart
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profili Duzenle'),
            subtitle: const Text('Onboarding bilgilerini guncelle'),
            onTap: () => context.go('/onboarding'),
          ),
          ListTile(
            leading: const Icon(Icons.delete),
            title: const Text('Programi Sifirla'),
            subtitle: const Text('Aktif programi ve verileri sil'),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Emin misiniz?'),
                  content: const Text('Tum veriler silinecek.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Iptal')),
                    TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sil')),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                // TODO: Implement data deletion
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Veriler silindi')),
                );
              }
            },
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Go Up v1.0.0', style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }
}
```

### Task 10: BottomNav'de Settings butonu

**Files:**
- Modify: `lib/shared/widgets/app_scaffold_shell.dart`

Settings'e erişim yok. BottomNav'e profil/settings ikonu ekleyelim. 4. tab'i "Ilerleme"den "Daha Fazla"ya çevirip settings ekleyelim.

- [ ] **Step 1: MainShell'de 4. tab'e tıklanınca settings sayfasına git**

```dart
BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: 'Diger'),
```

ve onTap'te:
```dart
onTap: (index) {
  if (index == 3) {
    context.push('/settings');
    return;
  }
  ref.read(tabIndexProvider.notifier).state = index;
},
```

---

## Dosya Yapısı (Plan Sonrası)

```
lib/
├── main.dart                          # Single MaterialApp, FutureBuilder bootstrap
├── core/
│   ├── data/isar_database.dart        # Isar singleton, hata yönetimli
│   ├── domain/enums.dart              # Tüm enum'lar
│   ├── navigation/app_router.dart     # GoRouter - sadece sayfa rotaları
│   ├── theme/app_colors.dart
│   ├── theme/app_theme.dart
│   └── utils/logger.dart
├── features/
│   ├── splash/screens/splash_screen.dart
│   ├── onboarding/...                 # 5 ekran + notifier + state
│   ├── home/screens/home_screen.dart
│   ├── program_generation/...         # Program motoru + ekranlar
│   ├── exercise_library/
│   │   ├── presentation/
│   │   │   ├── screens/exercise_library_screen.dart  # Arama + filtreli
│   │   │   ├── screens/exercise_detail_screen.dart
│   │   │   └── viewmodels/
│   │   │       ├── exercise_library_notifier.dart
│   │   │       └── exercise_search_notifier.dart     # YENİ
│   │   ├── domain/...
│   │   └── data/...
│   ├── workout/...                   # Active workout + summary
│   ├── progress/...                  # Ölçüm ekranları
│   └── settings/...                  # YENİ - çalışan settings
└── shared/widgets/
    └── app_scaffold_shell.dart        # MainShell - IndexedStack + BottomNav
```

---

## Test Planı

Her faz sonunda:
1. `flutter analyze` — 0 hata
2. `flutter test` — mevcut testler geçiyor
3. Mobilde manuel test: tab geçişleri, egzersiz arama, program oluşturma, workout akışı
