# Bardak — Implemented Features

12 modules are implemented. 5 have full Clean Architecture (domain + data + presentation),
4 are game-loop modules (domain entities + presentation only), and 3 are presentation-only.

---

## Feature Map

```mermaid
graph LR
  subgraph Full["Full Clean Architecture"]
    S[settings]
    W[word_pack]
    P[pre_game]
    R[rewards]
    T[themes]
  end

  subgraph GameLoop["Game Loop\n(domain entities + presentation)"]
    GS[alias_session]
    CR[alias_card_round]
    SWR[alias_single_word_round]
  end

  subgraph PresentationOnly["Presentation Only"]
    H[home]
    SP[splash]
    RU[rules]
  end
```

---

## 1. Settings

Persists and provides game rules and app preferences (locale, color theme, sound).

**Layer diagram**

```mermaid
flowchart TB
  SettingsBloc -->|GetAliasSettingsUseCase| SettingsRepository
  SettingsBloc -->|UpdateAliasSettingsUseCase| SettingsRepository
  SettingsBloc -->|GetAppSettingsUseCase| SettingsRepository
  SettingsBloc -->|UpdateAppSettingsUseCase| SettingsRepository
  SettingsRepository -.->|impl| SettingsRepositoryImpl
  SettingsRepositoryImpl --> SettingsLocalDataSourceImpl
  SettingsLocalDataSourceImpl --> SharedPreferences
```

**Entities**

- `AppSettingsEntity` — locale (`AppLocale`), color scheme (`AppColorScheme`)
- `AliasSettingsEntity` — `roundDuration`, `pointsToWin`, `allowSkipping`,
  `penaltyForSkipping`, `wordsPerCard`

**Use Cases** (4)

| Use Case | Direction |
|---|---|
| `GetAppSettingsUseCase` | read |
| `UpdateAppSettingsUseCase` | write |
| `GetAliasSettingsUseCase` | read |
| `UpdateGameSettingUseCase` | write |

**BLoC states**

```
SettingsState(appSettings, aliasSettings)   ← single state class with copyWith
```

**Screens:** `SettingsScreen`, `AppLanguagesList`

---

## 2. Word Pack

Fetches word packs from Firestore and caches them in Hive for offline play.
Supports per-locale packs with sync detection.

**Layer diagram**

```mermaid
flowchart TB
  AliasPacksBloc -->|ArePacksCachedUseCase| AliasPacksRepository
  AliasPacksBloc -->|FetchAndCacheAliasPacksUseCase| AliasPacksRepository
  AliasPacksBloc -->|GetAliasPacksUseCase| AliasPacksRepository
  AliasPacksRepository -.->|impl| AliasPacksRepositoryImpl
  AliasPacksRepositoryImpl --> AliasPacksLocalDataSourceImpl
  AliasPacksRepositoryImpl --> AliasPacksRemoteDataSourceImpl
  AliasPacksLocalDataSourceImpl --> Hive
  AliasPacksRemoteDataSourceImpl --> Firestore
```

**Entities**

- `AliasPackEntity` — `id`, `name`, `words: List<String>`, `image`, `imageBlurHash`
- `WordPackInfoResultEntity` — `packs: List<AliasPackEntity>`, locale
- `AliasPacksFallbacks` — static fallback packs when network unavailable

**Use Cases** (3)

| Use Case | Notes |
|---|---|
| `ArePacksCachedUseCase` | checks Hive + sync staleness |
| `FetchAndCacheAliasPacksUseCase` | Firestore → Hive |
| `GetAliasPacksUseCase` | reads from Hive cache |

**BLoC states** (sealed)

```
AliasPacksInitial
AliasPacksLoaded(packs, locale)
AliasPacksNotCached(fallbackPacks, error?)   ← degraded offline mode
```

**Startup flow**

```mermaid
sequenceDiagram
  participant App as main.dart
  participant Bloc as AliasPacksBloc
  participant Local as Hive
  participant Remote as Firestore

  App->>Bloc: CacheAliasPacksIfNeeded
  Bloc->>Local: arePacksCached(locale)
  alt not cached or stale
    Bloc->>Remote: fetchAliasPacks(locale)
    Remote-->>Bloc: List<AliasPackEntity>
    Bloc->>Local: cacheAliasPacks
  end
  Bloc->>Local: getAliasPacks(locale)
  Local-->>Bloc: WordPackInfoResultEntity
  Bloc-->>App: AliasPacksLoaded
```

**Screens:** `AliasPacksScreen`, `AliasLanguageSelectScreen`

---

## 3. Pre-Game Setup

Collects game mode, team names, and word pack selection before starting a session.

**Layer diagram**

```mermaid
flowchart TB
  PreGameBloc -->|GetPredefinedAliasTeamNamesUseCase| TeamNamesRepository
  TeamNamesRepository -.->|impl| TeamNamesRepositoryImpl
  TeamNamesRepositoryImpl --> TeamNamesLocalDataSourceImpl
  TeamNamesLocalDataSourceImpl --> SharedPreferences
```

**Entity**

- `PreGameEntity` — `aliasMode: AliasMode`, `teams: List<String>`, selected word pack & locale

**Game modes:** `aliasCardRound`, `singleWord`

**BLoC states** (sealed)

```
PreGameInitial
PreGameLoaded(preGameEntity)
PreGameUpdated(preGameEntity)
```

**Screens:** `AliasSettingsScreen`, `SetupTeamNamesScreen`

**Pre-game navigation flow**

```mermaid
flowchart LR
  Home -->|select mode| AliasSettings
  AliasSettings --> SetupTeamNames
  SetupTeamNames --> AliasPacks
  AliasPacks --> LanguageSelect
  LanguageSelect -->|back| AliasPacks
  SetupTeamNames -->|play| AliasSession
```

---

## 4. Rewards

Coin balance system with a daily mystery box mechanic.

**Layer diagram**

```mermaid
flowchart TB
  RewardsCubit -->|GetCoinsStateUseCase| RewardsRepository
  RewardsCubit -->|UpdateCoinsUseCase| RewardsRepository
  RewardsRepository -.->|impl| RewardsRepositoryImpl
  RewardsRepositoryImpl --> RewardsLocalDataSourceImpl
  RewardsLocalDataSourceImpl --> SharedPreferences
```

**Entity**

- `CoinBalanceEntity` — `coins: int`, `boxesDay: DateTime`, `openedBoxes: Map<int,bool>`
  - Auto-normalizes daily box state on deserialization
  - `fromJson`/`toJson` for SharedPreferences persistence

**Use Cases** (2)

| Use Case | Notes |
|---|---|
| `GetCoinsStateUseCase` | sync read, returns entity |
| `UpdateCoinsUseCase` | writes updated balance |

**Cubit** (not Bloc — simple method-driven state machine)

```
CoinBalanceEntity   ← state is the entity directly
```

Methods: `getCoinsState()`, `addCoins(amount)`, `openBox(boxIndex)`

**Screen:** `RewardsScreen`

---

## 5. Themes

Unlockable color theme system. Users spend coins to unlock themes.

**Layer diagram**

```mermaid
flowchart TB
  ThemesBloc -->|GetPurchasedThemesUseCase| PurchasedThemesRepository
  ThemesBloc -->|UpdatePurchasedThemesUseCase| PurchasedThemesRepository
  PurchasedThemesRepository -.->|impl| PurchasedThemesRepositoryImpl
  PurchasedThemesRepositoryImpl --> PurchasedThemesLocalDataSourceImpl
  PurchasedThemesLocalDataSourceImpl --> SharedPreferences
```

**Color schemes** (15 implemented)

`main`, `purple`, `yellow`, `blue`, `green`, `pink`, `red`, `dark`,
`turquoise`, `orange`, `brown`, `navy`, `mint`, `plum`, `grey`

Each is an `AppColors` subclass providing `main` gradient, `firstGradient`,
`secondGradient`, `secondary`, and semantic colors (`green`, `red`, etc.).

**Use Cases** (2)

| Use Case | Notes |
|---|---|
| `GetPurchasedThemesUseCase` | returns `List<AppColorScheme>` |
| `UpdatePurchasedThemesUseCase` | persists newly purchased scheme |

**BLoC states**

```
ThemesState(purchasedThemes: List<AppColorScheme>)
```

**Screen:** `ThemesScreen`

---

## 6. Game Session

Orchestrates a full Alias game: team rotation, round tracking, score accumulation,
and win condition detection. State is **in-memory only** — no persistence layer.

**Layer diagram**

```mermaid
flowchart TB
  ShellRoute -->|provides| AliasSessionBloc
  AliasSessionBloc --> AliasSessionEntity
  AliasSessionBloc -->|navigates to| AliasCardRoundBloc
  AliasSessionBloc -->|navigates to| AliasSingleWordRoundBloc
  AliasSessionBloc -->|navigates to| AliasRoundReviewBloc
  AliasCardRoundBloc -->|RoundCompleted| AliasSessionBloc
  AliasSingleWordRoundBloc -->|RoundCompleted| AliasSessionBloc
  AliasRoundReviewBloc -->|ReviewConfirmed| AliasSessionBloc
```

**Entities**

- `AliasSessionEntity` — full mutable game state
  - `teamStates: List<AliasTeamStateEntity>`
  - `currentTeamIndex`, `currentRoundIndex`
  - `words: List<String>`, `pendingReviewWords`
  - `isGameFinished`, `winningTeamIndex`
  - Business logic: `getWinningTeamIndex()`, `pagedReviewedWords()`
- `AliasTeamStateEntity` — `name`, `roundScores: List<int>`, computed `totalScore`
- `RoundResult` / `ReviewedWord` — per-word outcome after a round

**Game flow state machine**

```mermaid
stateDiagram-v2
  [*] --> RoundOverview : game starts
  RoundOverview --> Countdown : team ready
  Countdown --> AliasCardRound : aliasMode=card
  Countdown --> AliasSingleWordRound : aliasMode=singleWord
  AliasCardRound --> AliasRoundReview : time up
  AliasSingleWordRound --> AliasRoundReview : time up
  AliasRoundReview --> RoundOverview : next team
  RoundOverview --> GameSummary : winner found
  GameSummary --> [*]
```

**Win condition:** first team to reach `pointsToWin`; ties extend play until one
team leads at round end.

**Screens:** `AliasSessionScreen` (shell), `AliasRoundOverviewScreen`, `AliasCountdownScreen`,
`AliasRoundReviewScreen`, `AliasSummaryScreen`

---

## 7. Card Round

Displays a card of multiple words simultaneously. Player marks each as guessed or skipped.
Words and settings are passed from `AliasSessionBloc` at route creation time.

**Entity**

- `AliasCardRoundEntity` — `words: List<String>`, `wordsPerCard: int`, `soundsEnabled: bool`

**BLoC events** (sealed)

```
ToggleWord(wordIndex, isGuessed)
CompleteRoundRequested
```

**BLoC states** (sealed)

```
AliasCardRoundInitial
AliasCardRoundInProgress(currentCard, remainingWords, guessedCount, timer)
AliasCardRoundCompleted(reviewedWords, score)
```

**Screen:** `AliasCardRoundScreen`

---

## 8. Single Word Round

Shows one word at a time with a running countdown. Supports skipping with optional
penalty scoring.

**Entity**

- Single-word round configuration passed via constructor (no entity class)

**BLoC events** (sealed)

```
StartRound
WordGuessed
WordSkipped
RoundTimerTick
CompleteRound
```

**BLoC states** (sealed)

```
AliasSingleWordRoundInitial
AliasSingleWordRoundInProgress(currentWord, remainingSeconds, score)
AliasSingleWordRoundCompleted(reviewedWords, score)
```

**Screen:** `AliasSingleWordRoundScreen`

---

## 9. Home

Entry point after splash. Displays game modes and navigates to settings, rewards, and themes.

- No domain or data layer.
- Reads `AliasPacksBloc` and `SettingsBloc` state to enable/disable game start.
- **Screen:** `HomeScreen`

---

## 10. Splash

Initial loading screen. Waits for dependencies and navigates to `HomeScreen`.

- **Screen:** `SplashScreen`

---

## 11. Rules

Static screen showing Alias game rules. Content is localized.

- **Screen:** `AliasRulesScreen`

---

## Feature × Layer Matrix

| Feature | domain/entities | domain/repos | domain/usecases | data/sources | data/repos | presentation/bloc | presentation/ui |
|---------|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| settings | ✅ | ✅ | ✅ (4) | ✅ SharedPrefs | ✅ | ✅ Bloc | ✅ |
| word_pack | ✅ | ✅ | ✅ (3) | ✅ Hive + Firestore | ✅ | ✅ Bloc | ✅ |
| pre_game | ✅ | ✅ | ✅ (1) | ✅ SharedPrefs | ✅ | ✅ Bloc | ✅ |
| rewards | ✅ | ✅ | ✅ (2) | ✅ SharedPrefs | ✅ | ✅ Cubit | ✅ |
| themes | — | ✅ | ✅ (2) | ✅ SharedPrefs | ✅ | ✅ Bloc | ✅ |
| alias_session | ✅ | — | — | — | — | ✅ Bloc ×2 | ✅ |
| alias_card_round | ✅ | — | — | — | — | ✅ Bloc | ✅ |
| alias_single_word_round | — | — | — | — | — | ✅ Bloc | ✅ |
| home | — | — | — | — | — | — | ✅ |
| splash | — | — | — | — | — | — | ✅ |
| rules | — | — | — | — | — | — | ✅ |
