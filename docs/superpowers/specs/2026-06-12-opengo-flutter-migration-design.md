# OpenGo Flutter Migrasyon - Design Spec (Revize edilmiş)

> **Tarih:** 2026-06-12
> **Yazar:** OpenCode (AI Agent)
> **Proje:** OpenGo Android → Flutter Migrasyonu
> **Kapsam:** Tam Uygulama (Sprint 1-7)
> **Revizyon:** 15 maddelik güncelleme uygulandı

---

## 1. Ürün Vizyonu

OpenGo, kullanıcıya 3 dakika içinde kişiselleştirilmiş, bilimsel temelli, güvenli bir egzersiz programı sunan profesyonel fitness uygulamasıdır.

**Temel Değer Önermesi:**
- Sade, hızlı, profesyonel
- Kullanıcı dostu onboarding
- Kaliteli egzersiz verisi + program üretimi
- Offline-first (MVP'de backend yok)

**Desteklenen Hedefler:**
- Kilo verme
- Kas geliştirme
- Kuvvet kazanma
- Genel kondisyon
- Mobilite geliştirme
- Pelvik taban sağlığı

---

## 2. MVP Dışı (KESİNLİKLE EKLENMEYECEKLER)

- Backend / Cloud Sync / Firebase Auth
- Sosyal medya / Arkadaş / Liderlik tablosu
- AI sohbet / OpenAI entegrasyonu
- Health Connect / Google Fit / Apple Health
- Akıllı saat / CGM sensör
- Diyabet / Beslenme / Kalori takibi
- Kamera ile hareket analizi
- Abonelik / Premium üyelik
- Bildirim sistemi (şimdilik)

---

## 3. Hedef Platform

- **İlk hedef:** Android
- **Kod yapısı:** iOS desteği için hazır olmalı
- **Framework:** Flutter (SDK `>=3.9.0 <4.0.0`)

---

## 4. Mimari

### 4.1 Genel Yaklaşım

**Feature-First + Clean Architecture Hybrid**

```
lib/
├── core/                    # App-wide infrastructure
│   ├── config/             # App constants, environment
│   ├── theme/              # Light/Dark ThemeData, colors, typography
│   ├── navigation/         # AppRouter (go_router), routes
│   ├── utils/              # Logger, extensions, helpers
│   └── providers/          # App-level Riverpod providers
│
├── features/               # Feature modules (each with data/domain/presentation)
│   ├── onboarding/
│   ├── exercise_library/
│   ├── program_generation/
│   ├── workout/
│   └── progress/
│
├── shared/                  # Cross-feature widgets
│   └── widgets/
│
├── main.dart
└── app.dart
```

### 4.2 Feature Modül İç Yapısı

Her feature:
```
features/<feature_name>/
├── data/
│   ├── models/            # Isar entities (@Collection) — "Entity" suffix
│   ├── repositories/      # Implementation (Entity ↔ Domain mapping)
│   └── sources/           # Local data sources (Isar, JSON assets)
├── domain/
│   ├── models/            # Pure Dart models (freezed) — no suffix
│   ├── repositories/      # Abstract interfaces
│   └── usecases/          # Business logic
└── presentation/
    ├── screens/           # Flutter screens
    ├── widgets/           # Feature-specific widgets
    ├── viewmodels/        # Riverpod Notifiers
    └── states/            # Freezed state classes
```

**Naming Convention:**
- Data Layer: `UserProfileEntity`, `ExerciseEntity`, `ProgramEntity`, ...
- Domain Layer: `UserProfile`, `Exercise`, `Program`, ...
- Repository katmanında: `Entity → Domain` ve `Domain → Entity` mapping

### 4.3 Katmanlı Yapı

| Katman | Sorumluluk | Teknoloji |
|--------|-----------|-----------|
| **Presentation** | UI, State Management, Navigation | Flutter Widgets, Riverpod |
| **Domain** | Business logic, Models, Interfaces | Pure Dart, freezed |
| **Data** | Isar DB, Asset JSON, Repositories | Isar, json_serializable |

---

## 5. State Management

**Tek Seçim: Riverpod**

- `StateNotifier` / `AsyncNotifier` for complex state
- `StateProvider` for simple state
- `FutureProvider` / `StreamProvider` for async data
- `Provider` for dependencies (DI)

**Kural:** Provider kabul edilebilir, Bloc sadece gerçekten gerekli ise.

---

## 6. Local Database

**Tek Seçim: Isar**

**Neden Isar:**
- Flutter-native, modern
- Offline-first
- Type-safe collections
- Auto-increment ID desteği
- Async/await
- Indexing
- Full-text search

**Isar Entities (8 Collection — PainRegion kaldırıldı):**

```dart
@Collection()
class UserProfileEntity {
  Id id = 1; // Singleton pattern

  late int age;
  late String gender;
  double? height;        // Opsiyonel
  double? weight;        // Opsiyonel
  late String activityLevel;
  late String experienceLevel;
  late String goal;
  late String location;
  late int daysPerWeek;
  late int sessionDuration;
  late List<String> painRegions; // BodyPart string listesi
  late DateTime createdAt;
}

@Collection()
class ExerciseEntity {
  @Index(unique: true)
  late String id;
  late String name;
  late String description;
  late List<String> instructions;
  late String category;
  late String movementPattern;
  late bool isCompound;
  late int priority;
  late List<String> primaryMuscles;
  late List<String> secondaryMuscles;
  late String equipment;
  late String difficulty;
  late List<String> contraindications;
  late List<String> replacementExercises;
  late String imageStart;
  late String imageMiddle;
  late String imageEnd;
}

@Collection()
class ProgramEntity {
  Id id = Isar.autoIncrement;
  late String name;
  late int weeksDuration;
  late int daysPerWeek;
  late DateTime createdAt;
  late bool isActive;
}

@Collection()
class ProgramDayEntity {
  Id id = Isar.autoIncrement;
  late int programId;    // Foreign key (IsarLink yerine)
  late int dayNumber;
  late String focus;
  late bool isRestDay;
}

@Collection()
class ProgramExerciseEntity {
  Id id = Isar.autoIncrement;
  late int dayId;        // Foreign key
  late String exerciseId;
  late int order;
  late int sets;
  late String reps;
  late int restSeconds;
  String? notes;
}

@Collection()
class WorkoutSessionEntity {
  Id id = Isar.autoIncrement;
  late int programId;
  late int dayId;
  late DateTime startedAt;
  DateTime? completedAt;
  late bool isCompleted;
  late int durationSeconds;      // Yeni
  late int totalSetsCompleted;   // Yeni
}

@Collection()
class SetLogEntity {
  Id id = Isar.autoIncrement;
  late int sessionId;
  late String exerciseId;
  late int setNumber;
  late int reps;
  double? weight;
  late bool completed;           // Yeni
  late DateTime completedAt;
}

@Collection()
class BodyMeasurementEntity {
  Id id = Isar.autoIncrement;
  late DateTime date;
  double? weight;
  double? waist;
  double? chest;
  double? arm;
  double? thigh;     // Yeni
  double? calf;      // Yeni
}
```

---

## 7. Domain Modeller (freezed)

```dart
@freezed
class UserProfile with _$UserProfile {
  const factory UserProfile({
    required int age,
    required Gender gender,
    double? height,
    double? weight,
    required ActivityLevel activityLevel,
    required ExperienceLevel experienceLevel,
    required Goal goal,
    required WorkoutLocation location,
    required int daysPerWeek,
    required int sessionDuration,
    required List<BodyPart> painRegions,
  }) = _UserProfile;
}

@freezed
class Exercise with _$Exercise {
  const factory Exercise({
    required String id,
    required String name,
    required String description,
    required List<String> instructions,
    required ExerciseCategory category,
    required MovementPattern movementPattern,
    required bool isCompound,
    required int priority,
    required List<MuscleGroup> primaryMuscles,
    required List<MuscleGroup> secondaryMuscles,
    required EquipmentType equipment,
    required DifficultyLevel difficulty,
    required List<BodyPart> contraindications,
    required List<String> replacementExercises,
    required ExerciseImages images,
  }) = _Exercise;
}

@freezed
class Program with _$Program {
  const factory Program({
    required int id,
    required String name,
    required int weeksDuration,
    required int daysPerWeek,
    required List<ProgramDay> days,
    required DateTime createdAt,
    required bool isActive,
  }) = _Program;
}

@freezed
class ProgramDay with _$ProgramDay {
  const factory ProgramDay({
    required int id,
    required int programId,
    required int dayNumber,
    required String focus,
    required bool isRestDay,
    required List<ProgramExercise> exercises,
  }) = _ProgramDay;
}

@freezed
class ProgramExercise with _$ProgramExercise {
  const factory ProgramExercise({
    required int id,
    required int dayId,
    required Exercise exercise,
    required int order,
    required int sets,
    required String reps,
    required int restSeconds,
    String? notes,
  }) = _ProgramExercise;
}

@freezed
class WorkoutSession with _$WorkoutSession {
  const factory WorkoutSession({
    required int id,
    required int programId,
    required int dayId,
    required DateTime startedAt,
    DateTime? completedAt,
    required bool isCompleted,
    required int durationSeconds,
    required int totalSetsCompleted,
    required List<SetLog> setLogs,
  }) = _WorkoutSession;
}

@freezed
class SetLog with _$SetLog {
  const factory SetLog({
    required int id,
    required int sessionId,
    required String exerciseId,
    required int setNumber,
    required int reps,
    double? weight,
    required bool completed,
    required DateTime completedAt,
  }) = _SetLog;
}

@freezed
class BodyMeasurement with _$BodyMeasurement {
  const factory BodyMeasurement({
    required int id,
    required DateTime date,
    double? weight,
    double? waist,
    double? chest,
    double? arm,
    double? thigh,
    double? calf,
  }) = _BodyMeasurement;
}
```

---

## 8. Enum'lar

```dart
enum Gender { male, female }

enum ActivityLevel {
  sedentary,
  lightlyActive,
  moderatelyActive,
  veryActive
}

enum ExperienceLevel { beginner, intermediate, advanced }

enum Goal {
  loseWeight,
  buildMuscle,
  gainStrength,
  generalHealth,
  mobility,
  pelvicHealth
}

enum WorkoutLocation { home, gym }

enum ExerciseCategory {
  chest,
  back,
  legs,
  shoulders,
  arms,
  core,
  mobility,
  pelvicFloor
}

enum EquipmentType {
  bodyweight,
  dumbbell,
  barbell,
  resistanceBand,
  machine,
  kettlebell
}

enum MuscleGroup {
  chest,
  back,
  shoulders,
  biceps,
  triceps,
  forearms,
  quadriceps,
  hamstrings,
  glutes,
  calves,
  core,
  hipFlexors,
  pelvicFloor
}

enum BodyPart {
  neck,
  shoulder,
  elbow,
  wrist,
  lowerBack,
  hip,
  knee,
  ankle
}

enum DifficultyLevel { beginner, intermediate, advanced }

enum MovementPattern {
  push,
  pull,
  squat,
  hinge,
  lunge,
  carry,
  rotation,
  core,
  mobility
}

enum SplitType { fullBody, upperLower, pushPullLegs, custom }
```

---

## 9. Program Generation Rules

**Kural:** Kurallar `assets/program_rules.json` dosyasında tutulacak. Kod içinde **hiçbir split hardcode edilmeyecek**. Tamamı JSON konfigürasyonlarından okunacaktır.

**JSON Yapısı:**
```json
{
  "experienceRules": {
    "BEGINNER": {
      "maxDaysPerWeek": 3,
      "setsRange": [2, 3],
      "repsRange": "10-15",
      "restSeconds": 60,
      "splitType": "FULL_BODY"
    },
    "INTERMEDIATE": {
      "maxDaysPerWeek": 4,
      "setsRange": [3, 4],
      "repsRange": "8-12",
      "restSeconds": 90,
      "splitType": "UPPER_LOWER"
    },
    "ADVANCED": {
      "maxDaysPerWeek": 6,
      "setsRange": [4, 5],
      "repsRange": "6-12",
      "restSeconds": 120,
      "splitType": "PUSH_PULL_LEGS"
    }
  },
  "goalRules": {
    "LOSE_WEIGHT": { "repRange": "12-15", "restSeconds": 45, "includeCardio": true },
    "BUILD_MUSCLE": { "repRange": "8-12", "restSeconds": 90, "includeCardio": false },
    "GAIN_STRENGTH": { "repRange": "4-6", "restSeconds": 120, "includeCardio": false },
    "GENERAL_HEALTH": { "repRange": "10-15", "restSeconds": 60, "includeCardio": true },
    "MOBILITY": { "repRange": "10-15", "restSeconds": 60, "includeCardio": false },
    "PELVIC_HEALTH": { "repRange": "10-15", "restSeconds": 60, "includeCardio": false }
  },
  "locationRules": {
    "HOME": { "allowedEquipment": ["BODYWEIGHT", "RESISTANCE_BAND", "DUMBBELL"] },
    "GYM": { "allowedEquipment": ["BODYWEIGHT", "DUMBBELL", "BARBELL", "RESISTANCE_BAND", "MACHINE", "KETTLEBELL"] }
  },
  "durationRules": {
    "20": { "maxExercises": 4, "maxSetsPerExercise": 2 },
    "30": { "maxExercises": 5, "maxSetsPerExercise": 3 },
    "45": { "maxExercises": 6, "maxSetsPerExercise": 3 },
    "60": { "maxExercises": 7, "maxSetsPerExercise": 4 },
    "90": { "maxExercises": 9, "maxSetsPerExercise": 4 }
  },
  "safetyRules": {
    "painContraindications": {
      "LOWER_BACK": ["BARBELL_DEADLIFT", "BARBELL_SQUAT", "GOOD_MORNING"],
      "SHOULDER": ["BARBELL_OVERHEAD_PRESS", "BEHIND_NECK_PRESS"],
      "KNEE": ["BARBELL_BACK_SQUAT", "LEG_EXTENSION", "LUNGE"],
      "NECK": ["BARBELL_SHRUG", "NECK_FLEXION"],
      "ELBOW": ["BARBELL_CURL", "TRICEP_DIP", "SKULL_CRUSHER"],
      "WRIST": ["BARBELL_BENCH_PRESS", "PUSH_UP"],
      "HIP": ["DEEP_HIP_FLEXOR_STRETCH", "PIGEON_POSE"],
      "ANKLE": ["HEAVY_CALF_RAISE", "BOX_JUMP"]
    }
  },
  "splitTemplates": {
    "FULL_BODY_2": ["FULL_BODY", "REST", "FULL_BODY"],
    "FULL_BODY_3": ["FULL_BODY", "REST", "FULL_BODY", "REST", "FULL_BODY"],
    "UPPER_LOWER_4": ["UPPER", "LOWER", "REST", "UPPER", "LOWER"],
    "PPL_6": ["PUSH", "PULL", "LEGS", "REST", "PUSH", "PULL", "LEGS"]
  }
}
```

**Yükleme Akışı:**
1. App init sırasında `ProgramRulesRepository` dosyayı okur
2. JSON → Dart `ProgramRules` modeline parse edilir
3. Uygulama belleğinde (memory) cache'lenir
4. `GenerateProgramUseCase` yalnızca JSON kurallarını okur
5. **Hiçbir split template hardcode edilmez**

---

## 10. Program Üretim Akışı (Güncellenmiş)

```
1. Profil oku (UserProfile + painRegions)
2. Lokasyonu oku (WorkoutLocation)
3. Kuralları yükle (program_rules.json)
4. Split template seç (experienceRules + splitTemplates)
5. Egzersizleri filtrele:
   - Location'a göre equipment filter
   - Pain regions'a göre contraindications filter
   - ExperienceLevel'a göre difficulty filter
6. Movement Pattern dengesi uygula
   - Aynı hareket tiplerinin üst üste gelmesini önle
7. Compound hareket önceliği uygula
   - priority: 1 (Ana hareket) önce
   - priority: 2 (Yardımcı) sonra
   - priority: 3 (İzolasyon) en son
8. Hedefe uygun dağılım uygula
9. Günleri oluştur (ProgramDay)
10. Egzersizleri dağıt (split template'e göre)
11. Set/tekrar ata (ExperienceConfig + GoalConfig)
12. Programı kaydet (Isar)
```

**Algoritma Prensipleri:**
- Kategoriye göre dağıtım yerine **movement pattern dengesi** öncelikli
- **Compound hareket önceliği** (isCompound = true)
- **Priority sırası** (1 → 2 → 3)
- Ağrı filtreleri, ekipman filtreleri, süre limitleri
- İzolasyon egzersizleri sonradan eklenecek

---

## 11. Ekranlar & Navigation (Revize)

### 11.1 Ekran Listesi

| # | Ekran | Route | Açıklama |
|---|-------|-------|----------|
| 1 | Splash | `/` | Logo, init check |
| 2 | Onboarding | `/onboarding` | 5 adımlı form (PageView) |
| 3 | Home | `/home` | Dashboard, aktif program |
| 4 | Exercise Library | `/exercises` | Liste, arama, filtre |
| 5 | Exercise Detail | `/exercises/:id` | Detay, talimatlar |
| 6 | Program | `/program` | Aktif program günleri |
| 7 | Workout Day | `/program/day/:id` | Gün egzersizleri |
| 8 | Active Workout | `/workout/session/:id` | Set kaydı, timer |
| 9 | Workout Summary | `/workout/summary/:id` | Özet |
| 10 | Progress | `/progress` | Ölçüm listesi |
| 11 | Add Measurement | `/progress/add` | Yeni ölçüm |
| 12 | Settings | `/settings` | Profil, tema |

### 11.2 Router Yapısı (Nested Routes)

```
/
├─ onboarding
├─ home
├─ exercises
│   └─ :id
├─ program
│   └─ day/:id
├─ workout
│   ├─ session/:id
│   └─ summary/:id
├─ progress
│   └─ add
└─ settings
```

GoRouter nested route yaklaşımı kullanılacaktır.

### 11.3 Navigation Akışı

```
Splash
  ↓ (onboardingComplete?)
  ├── true → Home
  └── false → Onboarding (PersonalInfo → FitnessLevel → WorkoutPreferences → Goal → BodyPain)
                    ↓
                  Home
                    ↓
        ┌───────────┼───────────┐
        ↓           ↓           ↓
      Program    Exercises   Progress
        ↓           ↓           ↓
    WorkoutDay   ExerciseDetail  AddMeasurement
        ↓
   ActiveWorkout
        ↓
   WorkoutSummary
```

### 11.4 Bottom Navigation

Home ekranında BottomNavigationBar:
- **Ana Sayfa** (icon: home)
- **Program** (icon: fitness_center)
- **Egzersizler** (icon: search)
- **İlerleme** (icon: trending_up)

---

## 12. Onboarding Detayları

### 12.1 Ekranlar (5 Adım)

1. **PersonalInfoScreen**
   - Yaş (TextField, number)
   - Cinsiyet (ToggleButtons: Erkek / Kadın)
   - Boy (TextField, cm) — **Opsiyonel**
   - Kilo (TextField, kg) — **Opsiyonel**

2. **FitnessLevelScreen**
   - Aktivite seviyesi (Radio: Hareketsiz, Az, Orta, Çok)
   - Deneyim seviyesi (Radio: Başlangıç, Orta, İleri)

3. **WorkoutPreferencesScreen**
   - Ortam (Toggle: Ev / Spor Salonu)
   - Haftalık gün sayısı (Slider: 2-6)
   - Seans süresi (Chips: 20, 30, 45, 60, 90 dk)

4. **GoalScreen**
   - Hedef (Grid: Kilo verme, Kas, Kuvvet, Genel sağlık, Mobilite, Pelvik)

5. **BodyPainScreen**
   - Vücut haritası (Chips: Boyun, Omuz, Dirsek, Bilek, Bel, Kalça, Diz, Ayak bileği)
   - Her bölge: "Ağrı var / Yok"

### 12.2 State Management

`OnboardingNotifier` (StateNotifier):
- State: `OnboardingState` (freezed)
- Progress: 0-4 index
- Validation: Her adım için required fields (yaş, cinsiyet zorunlu; boy/kilo opsiyonel)
- Completion: Son adımda UserProfile kaydet (painRegions içinde)

---

## 13. Egzersiz Kütüphanesi

### 13.1 Seed Data

- **Dosya:** `assets/exercises.json`
- **İçerik:** 100+ egzersiz (mevcut OpenGo'dan kopyalanacak + yeni alanlar eklenecek)
- **Yükleme:** App first launch'ta `ExerciseSeedLoader` dosyayı okur, Isar'a yazar
- **Sonraki launch:** Skip (count check)

### 13.2 Yeni Egzersiz Veri Standardı

Her egzersizde aşağıdaki alanlar bulunacaktır:

```json
{
  "id": "BARBELL_BENCH_PRESS",
  "name": "Barbell Bench Press",
  "description": "Barbell ile yatay gogus presi",
  "instructions": ["Bank uzerine uzan", "Barbell'i tut", "Kontrollu indir", "Patlayici it"],
  "category": "CHEST",
  "movementPattern": "PUSH",
  "isCompound": true,
  "priority": 1,
  "difficulty": "INTERMEDIATE",
  "equipment": "BARBELL",
  "primaryMuscles": ["CHEST", "TRICEPS"],
  "secondaryMuscles": ["SHOULDERS"],
  "contraindications": ["SHOULDER", "WRIST"],
  "replacementExercises": ["DUMBBELL_BENCH_PRESS", "PUSH_UP"],
  "images": {
    "startPositionUrl": "bench_press_start",
    "midPositionUrl": "bench_press_mid",
    "endPositionUrl": "bench_press_end"
  }
}
```

**Alan Açıklamaları:**
- `movementPattern`: PUSH, PULL, SQUAT, HINGE, LUNGE, CARRY, ROTATION, CORE, MOBILITY
- `isCompound`: true = Bileşik hareket (Squat, Deadlift, Bench Press), false = İzolasyon (Curl, Raise)
- `priority`: 1 = Ana hareket, 2 = Yardımcı hareket, 3 = İzolasyon hareketi

### 13.3 Ekranlar

- **ExerciseLibraryScreen:**
  - Arama bar (arama: isim, kas, ekipman)
  - Kategori filtre (Chips/Scroll)
  - Liste (ListView / GridView)
  - Her kart: İsim, Kategori, Zorluk, Ekipman, Compound/Isolation badge

- **ExerciseDetailScreen:**
  - Başlık, açıklama
  - Talimatlar (numbered list)
  - Kategoriler, kas grupları, ekipman
  - Movement Pattern, Compound/Isolation, Priority
  - Kontraendikasyonlar
  - Alternatif egzersizler
  - Görsel placeholder (imageStart, imageMiddle, imageEnd)

---

## 14. Workout (Antrenman) Ekranları

### 14.1 Program Detail

- Program başlığı, haftalık gün sayısı
- Gün listesi (Card'lar)
- Her gün: Focus, egzersiz sayısı, süre
- Tamamlanma durumu (checkmark)

### 14.2 Workout Day

- Gün başlığı, focus
- Egzersiz listesi (sıralı)
- Her egzersiz: İsim, Set sayısı, Tekrar, Dinlenme
- "Başlat" butonu

### 14.3 Active Workout

- Egzersiz adı, set bilgisi
- Set tamamlama checkbox
- Tekrar sayısı (TextField)
- Kilo (TextField, opsiyonel)
- Dinlenme sayacı (countdown timer)
- Sonraki egzersiz preview
- "Antrenmanı Bitir" butonu

### 14.4 Workout Summary

- Tamamlanan set sayısı (WorkoutSession.totalSetsCompleted)
- Toplam süre (WorkoutSession.durationSeconds)
- Hacim (kg × tekrar)
- Egzersiz başına performans
- "Ana Sayfaya Dön"

---

## 15. Progress (İlerleme)

### 15.1 Ekranlar

- **ProgressScreen:**
  - Ölçüm listesi (tarih sıralı)
  - Son ölçüm özet kartı
  - "Yeni Ölçüm" FAB

- **AddMeasurementScreen:**
  - Kilo (kg)
  - Bel (cm)
  - Göğüs (cm)
  - Kol (cm)
  - **Bacak (cm)** — Yeni
  - **Baldır (cm)** — Yeni
  - Tarih (DatePicker)
  - "Kaydet" button

### 15.2 Not

Basit grafikler Sprint 6'da eklenebilir.

---

## 16. Tema

### 16.1 Renkler

```dart
class AppColors {
  // Primary
  static const Color primary = Color(0xFF1976D2);
  static const Color primaryLight = Color(0xFF63A4FF);
  static const Color primaryDark = Color(0xFF004BA0);
  
  // Secondary
  static const Color secondary = Color(0xFF388E3C);
  static const Color secondaryLight = Color(0xFF6ABF69);
  static const Color secondaryDark = Color(0xFF00600F);
  
  // Semantic
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF388E3C);
  static const Color warning = Color(0xFFF57C00);
  
  // Neutral
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF212121);
  static const Color onBackground = Color(0xFF212121);
}
```

### 16.2 ThemeData

```dart
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),
    );
  }
  
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
      ),
    );
  }
}
```

---

## 17. Logging

```dart
class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
    ),
  );
  
  static void debug(String message) {
    if (kDebugMode) _logger.d(message);
  }
  
  static void info(String message) => _logger.i(message);
  static void warning(String message) => _logger.w(message);
  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }
}
```

---

## 18. Dependencies (pubspec.yaml)

```yaml
environment:
  sdk: ">=3.9.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter
  
  # UI
  cupertino_icons: ^1.0.8
  
  # State Management
  flutter_riverpod: ^2.5.1
  
  # Navigation
  go_router: ^13.2.1
  
  # Database
  isar: ^3.1.8
  isar_flutter_libs: ^3.1.8
  
  # Serialization
  freezed_annotation: ^2.4.1
  json_annotation: ^4.8.1
  
  # Local Storage
  shared_preferences: ^2.2.2
  
  # Logging
  logger: ^2.0.2
  
  # Utils
  intl: ^0.19.0
  path_provider: ^2.1.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  
  # Code Generation
  build_runner: ^2.4.9
  freezed: ^2.4.5
  json_serializable: ^6.7.1
  isar_generator: ^3.1.8

flutter:
  uses-material-design: true
  assets:
    - assets/exercises.json
    - assets/program_rules.json
```

---

## 19. Sprint Planı (Test Stratejisi Güncellendi)

### Sprint 1: Altyapı (3-4 gün)
- Flutter proje kurulumu
- Clean Architecture + Feature-first yapı
- Isar kurulumu + 8 Entity
- Riverpod + go_router (nested routes)
- Light/Dark tema
- Logger
- SplashScreen

### Sprint 2: Onboarding + User Profile + Test (3-4 gün)
- 5 adımlı onboarding ekranları
- UserProfileEntity + UserProfile (opsiyonel height/weight)
- painRegions içinde
- Validation logic
- Onboarding completion check
- **Testler:** Onboarding Notifier testleri, Validation testleri

### Sprint 3: Egzersiz Kütüphanesi (3-4 gün)
- exercises.json (yeni standard: movementPattern, isCompound, priority)
- ExerciseEntity + Exercise model
- ExerciseLibraryScreen
- ExerciseDetailScreen
- Arama + filtre

### Sprint 4: Program Motoru + Test (4-5 gün)
- program_rules.json (splitTemplates eklendi)
- ProgramGenerationRules parser
- GenerateProgramUseCase (movement pattern, compound öncelik)
- ProgramRepository (FK ile, Link yok)
- ProgramDetailScreen
- ProgramDayScreen
- **Testler:** Program Generation testleri, Rule parsing testleri

### Sprint 5: Workout Ekranları + Test (4-5 gün)
- WorkoutSessionEntity (durationSeconds, totalSetsCompleted)
- SetLogEntity (completed)
- ActiveWorkoutScreen
- WorkoutSummaryScreen
- Rest timer
- Set kayıt logic
- **Testler:** Workout flow testleri, Session testleri

### Sprint 6: Progress + UX (3-4 gün)
- BodyMeasurementEntity (thigh, calf)
- ProgressScreen
- AddMeasurementScreen
- Animasyonlar
- Error handling
- Loading states

### Sprint 7: Integration Test + Polish + Release (3-4 gün)
- Integration test'ler (end-to-end workout flow)
- Performans testleri
- Release hazırlığı

---

## 20. Validasyon Checklist

- [ ] Build başarılı
- [ ] Isar database oluşuyor (8 collection)
- [ ] Seed data (100+ egzersiz) yüklendi
- [ ] Onboarding 5 adım tamamlanıyor (boy/kilo opsiyonel)
- [ ] UserProfile kaydediliyor (painRegions içinde)
- [ ] Program kuralları JSON'dan okunuyor (splitTemplates dahil)
- [ ] Program oluşturuluyor (movement pattern + compound öncelik)
- [ ] Antrenman başlatılıp set kaydediliyor (completed flag)
- [ ] İlerleme ölçümü kaydediliyor (thigh, calf dahil)
- [ ] Light + Dark tema çalışıyor
- [ ] Navigation tüm ekranları kapsıyor (nested routes)
- [ ] Bottom navigation çalışıyor
- [ ] Test coverage: Sprint 2, 4, 5 unit testleri
- [ ] Integration test: workout flow

---

## 21. Geliştirme Felsefesi

Her kod yazma kararında sor:

> **"Bu özellik kullanıcıya ciddi değer katıyor mu?"**

Katmıyorsa ekleme.

**Öncelik sırası:**
1. Egzersiz kalitesi
2. Program kalitesi
3. Kullanıcı deneyimi
4. Kod kalitesi

**Hedef:** 3 dakika içinde kullanıcıya anlamlı ve güvenli bir egzersiz programı verebilmek.

**Kural:** Kod içerisinde fitness kuralları hardcode edilmeyecek, tamamı JSON konfigürasyonlarından okunacaktır.

---

## 22. Asset Listesi

| Dosya | Kaynak | Hedef | Not |
|-------|--------|-------|-----|
| `exercises.json` | `OpenGo/app/src/main/assets/exercises.json` | `go_up/assets/exercises.json` | Yeni alanlar eklenecek (movementPattern, isCompound, priority) |
| `program_rules.json` | `OpenGo/app/src/main/assets/program_rules.json` | `go_up/assets/program_rules.json` | splitTemplates eklenecek |

---

## 23. Mevcut Kotlin → Dart Mapping (Revize)

| Kotlin (OpenGo) | Dart (Flutter) | Dosya | Not |
|-----------------|----------------|-------|-----|
| `data/local/entity/*.kt` | `features/*/data/models/*_entity.dart` | Isar @Collection | Entity suffix |
| `data/repository/*Impl.kt` | `features/*/data/repositories/*.dart` | Isar queries + Entity↔Domain mapping | |
| `domain/model/*.kt` | `features/*/domain/models/*.dart` | freezed | No suffix |
| `domain/repository/*.kt` | `features/*/domain/repositories/*.dart` | abstract class | |
| `domain/usecase/*.kt` | `features/*/domain/usecases/*.dart` | class with call() | |
| `domain/rules/*.kt` | `features/program_generation/domain/rules/*.dart` | const rules | JSON-based |
| `ui/*Screen.kt` | `features/*/presentation/screens/*.dart` | StatelessWidget | |
| `ui/*ViewModel.kt` | `features/*/presentation/viewmodels/*.dart` | StateNotifier | |
| `core/di/*.kt` | `core/providers.dart` | Riverpod providers | |
| `core/navigation/*.kt` | `core/navigation/router.dart` | GoRouter | Nested routes |
| `core/theme/*.kt` | `core/theme/*.dart` | ThemeData | |

---

*Spec revize edildi. Tüm 15 maddelik güncelleme uygulandı. Implementasyon planı için `writing-plans` skill'i çağrılacak.*
