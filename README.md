# 🏏 Gully Cricket Scoring App (Flutter Android + Java Spring Boot)

An interactive, responsive, animated **Gully / Street Cricket** scoring application developed with **Flutter** for Android mobile devices and **Java Spring Boot 3** for backend synchronization, featuring offline-first local persistence with **SQLite**.

Designed with the **Cyber Turf & Daylight Stadium Theme** (lush pitch green, electric amber, coral red, and stadium glass styling), equipped with smooth animations, authentic street cricket rules, and offline-first reliability.

---

## ✨ Features & Authentic Gully Cricket Rules

### 🧤 1. Street Cricket Rules Engine
- **One-Tip One-Hand Catch (1T1H):** Dedicated one-touch shortcut on the scoring keypad and auto-dismissal modal for the iconic street rule where catching with one hand after one bounce is OUT!
- **Last Man Standing:** Configurable rule allowing the last batter to continue batting alone from both ends until dismissed.
- **Rooftop / Balcony Direct Hit:** Lost ball over a neighbor's terrace or window results in an automatic out + retrieve penalty.
- **No LBW (Default Disabled):** Leg Before Wicket is disabled per standard street cricket customs.
- **Street Extras Rules:** Configurable Wide and No-Ball penalty runs with re-bowl delivery triggers.

### ⚡ 2. Interactive & Animated UI
- **Animated Stadium Striped Scoreboard:**
  - Pulsating score display on every run and wicket update.
  - Live pulsing red badge (`● LIVE`) and team banner.
  - Dynamic Current Run Rate (CRR), Required Run Rate (RRR), and 2nd innings chase target progress.
  - Active Batters Crease card with striker highlight (`* 🏏`), balls faced, boundaries (4s, 6s), and strike rates.
  - Active Bowler Figures card with figures (overs, maidens, runs conceded, wickets taken, economy).
  - Quick Strike Swap (`⇄ SWAP STRIKE`) and Bowler Selector.
- **Horizontal Ball Ticker (`BallTicker`):**
  - Over timeline with outcome bubbles: `●` Dot (Grey), `1/2/3` Runs (Emerald), `4` Four (Cyan Laser), `6` Six (Electric Gold), `W` / `1T` Wicket (Red / Coral), `Wd/Nb` Extras (Amber).
- **Pinned Bottom Scoring Keypad (`ScoringKeypad`):**
  - Instant zero-scrolling access to:
    - Primary Runs: `0 (DOT)`, `1 (RUN)`, `2 (RUNS)`, `3 (RUNS)`.
    - Boundaries: `4 (⚡ FOUR)`, `6 (🚀 SIX)`.
    - Street Special: `🧤 1-TIP OUT` (One-touch street catch dismissal).
    - Dismissal Menu: `💥 WICKET` (Clean Bowled, Caught, Run Out, Rooftop Hit, Stumped, Hit Wicket).
    - Utility Controls: `+ EXTRAS (Wd/Nb)`, `⇄ SWAP STRIKE`, `↩ UNDO`.
- **Full-Screen Celebration Overlays:**
  - Exploding particle physics and celebratory fanfare for `FOUR`, `SIX`, `ONE_TIP_ONE_HAND`, `WICKET`, and `VICTORY`.
- **Pitch Preparation Loading Overlay:**
  - 2-second pitch animation with bouncing tennis ball, squash/stretch shadow, spinning ball, progress bar, and rotating funny street cricket messages.
- **Player of the Match (MVP):**
  - Automatically calculated based on all-round scoring: `Runs*1 + 6s*2 + 4s*1 + Wkts*25 + Maidens*15`.
- **Full Match Scorecard:**
  - Batting figures (R, B, 4s, 6s, SR, Dismissal) and bowling figures (O, M, R, W, Econ) for both innings.

---

## 🛠️ Architecture & Tech Stack

```
Gulling Cricket App/
├── backend/                       # Spring Boot 3 Java Backend (Port 8085)
│   ├── src/main/java/com/gallicricket/backend/
│   │   ├── config/                # CorsConfig, WebSocketConfig, DataInitializer
│   │   ├── controller/            # MatchController (REST API)
│   │   ├── dto/                   # CreateMatchRequest, RecordBallRequest
│   │   ├── model/                 # CricketMatch, Innings, Team, Player, BallEvent, GullyRules
│   │   ├── repository/            # CricketMatchRepository, BallEventRepository
│   │   └── service/               # CricketScoringService, CommentaryGenerator
│   ├── pom.xml
│   └── application.properties
│
├── lib/                           # Flutter Android Mobile Application
│   ├── main.dart                  # App root, Material 3 theme & screen coordinator
│   ├── models/                    # MatchModel, TeamModel, PlayerModel, InningsModel, BallEventModel, GullyRulesModel
│   ├── screens/
│   │   ├── team_setup_screen.dart # Team creation, 3D coin toss animation & overs configuration
│   │   ├── live_scoring_screen.dart # Live scoreboard, batting pair, bowler figures, over ticker & keypad
│   │   ├── innings_break_screen.dart # Innings break summary, chase target & required run rate
│   │   └── match_finish_screen.dart  # Golden trophy fanfare, result summary & MVP award
│   ├── services/
│   │   ├── cricket_service.dart   # Offline-first scoring engine & backend synchronization
│   │   └── database_helper.dart   # Local SQLite (sqflite) persistence & resume engine
│   ├── theme/
│   │   └── colors.dart            # Daylight Stadium & Cyber Turf color palette
│   └── widgets/
│       ├── scoring_keypad.dart    # Pinned scoring keypad, dismissals & extras sheets
│       ├── celebration_overlay.dart # Exploding particle celebration overlays
│       ├── pitch_loading_overlay.dart # 2-second animated bouncing tennis ball loading screen
│       ├── turf_background.dart   # Stadium striped grass canvas with sun glare
│       └── modals.dart            # Next batter, bowler picker, rules & full scorecard modals
│
├── test/                          # Unit and widget tests
│   └── widget_test.dart
├── run-app.bat                    # One-click Windows launcher (Backend + Flutter)
└── pubspec.yaml
```

---

## 🚀 How to Run the Application

### Option A: One-Click Windows Launcher
Double-click `run-app.bat` in the project root directory. It will start both the Java Spring Boot Backend and launch the Flutter Application!

### Option B: Manual Launch

#### 1. Start the Java Spring Boot Backend (Optional for Online Sync)
```bash
cd backend
mvn spring-boot:run
```
- **Backend Port:** `http://localhost:8085`
- **REST Endpoints:** `http://localhost:8085/api/matches`
- **H2 Database Console:** `http://localhost:8085/h2-console` (JDBC URL: `jdbc:h2:file:./data/gallicricketdb`, User: `sa`, Password: empty)

#### 2. Run the Flutter Application
```bash
flutter pub get
flutter run
```

---

## 📡 REST API Endpoints (Java Backend)

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/matches` | Get all matches list |
| `GET` | `/api/matches/{id}` | Get match details with live innings score |
| `POST` | `/api/matches` | Create a new match with custom teams and gully rules |
| `POST` | `/api/matches/{id}/ball` | Record a ball delivery (runs, extras, wicket, shot zone) |
| `POST` | `/api/matches/{id}/undo` | Undo the last recorded ball delivery |
| `POST` | `/api/matches/{id}/start-second-innings` | Transition match to 2nd innings chase |
| `POST` | `/api/matches/{id}/bowler` | Change active bowler |
| `POST` | `/api/matches/{id}/striker` | Change active striker |
| `POST` | `/api/matches/{id}/swap-strike` | Swap striker and non-striker positions |
| `DELETE` | `/api/matches/{id}` | Delete/reset match |

---

## 📱 Offline Functionality
The application is built **offline-first**:
- All match creation, ball-by-ball updates, strike rotations, overs calculations, wickets, undo, and innings transitions are processed locally via `CricketService` and persisted in **SQLite** (`sqflite`).
- When internet or the backend server is reachable, the app automatically synchronizes match scores in the background.
