# MyMahalla - Citizen Complaint Management System

## Project Overview
Flutter mobile/web app for managing citizen complaints (murojaatlar) at the mahalla (neighborhood) level in Uzbekistan. The app name "MyMahalla" represents the local neighborhood community platform. UI language is Uzbek (Latin) with some Russian labels.

## Tech Stack
- **Framework:** Flutter 3.7+ / Dart
- **SDK:** ^3.7.2
- **State Management:** ChangeNotifier (ComplaintStore) + ListenableBuilder
- **Persistence:** SharedPreferences (JSON serialization, key: `mymahalla_complaints`)
- **Dependencies:** shared_preferences, intl, cupertino_icons
- **Design System:** Material 3 with custom theme, primary color `#6C5CE7`

## Architecture
No backend — all data is stored locally via SharedPreferences. Seed data is loaded on first launch.

### Directory Structure
```
lib/
  main.dart              # App entry, MainShell with bottom nav (Asosiy + Profil)
  models/
    complaint.dart       # Complaint, TimelineEntry, Feedback, Appeal models
  data/
    complaint_store.dart # ChangeNotifier store — CRUD, search, delegation, feedback
    constants.dart       # Design tokens, categories, statuses, workers, mahallas, tumans
    seed.dart            # 8 seed complaints for demo
  pages/
    citizen_page.dart    # Citizen-facing: home, complaint form, tracker, detail, public list
    profile_page.dart    # Citizen profile: phone login, personal complaints list
    mahalla_page.dart    # Mahalla raisi dashboard: review, delegate, reject complaints
    worker_page.dart     # Worker dashboard: assigned tasks, start work, resolve
    tuman_page.dart      # Tuman (district) admin: ratings, appeals, all complaints
  widgets/
    complaint_card.dart  # Reusable complaint list item
    status_badge.dart    # Status chip (color-coded)
    star_rating.dart     # 5-star rating widget
    timeline_widget.dart # Vertical timeline for complaint history
```

### User Roles & Access
| Role | Page | Login | Purpose |
|------|------|-------|---------|
| Citizen (Fuqaro) | CitizenPage, ProfilePage | Phone number | Submit & track complaints |
| Mahalla Raisi | MahallPage | raisi/1234 | Review, delegate, reject |
| Worker (Xodim) | WorkerPage | select worker/1234 | Execute assigned tasks |
| Tuman Xokim | TumanPage | tuman/5678 | Oversee, handle appeals |

**Note:** MahallPage, WorkerPage, TumanPage are NOT wired into the main navigation (MainShell only has CitizenPage + ProfilePage). They exist as standalone pages accessible separately.

### Complaint Lifecycle
`new` -> `reviewed` -> `delegated` -> `inprogress` -> `resolved`
                                                     -> `rejected`
After `resolved`: citizen can submit Feedback (stars + comment).
If unsatisfied: citizen can submit Appeal -> Tuman reviews (approve/reject).

### Key Data Models
- **Complaint:** id, ticketId (MM-2026-XXX), type (public/personal), category, title, description, address, mahallId, tumanId, citizenName, citizenPhone, photos, status, assignedTo, timeline[], feedback?, appeal?
- **Categories:** road, water, electricity, garbage, education, health, docs, social, housing, other
- **Workers:** raisi, xokim, yoshlar, ayollar, profil, soliq, ijtimoiy

## Build & Run
```bash
flutter pub get
flutter run                  # default device
flutter run -d chrome        # web
flutter run -d windows       # Windows desktop
flutter build web            # production web build
```

## Conventions
- All UI text is in Uzbek (Latin script) with Russian subtitles where applicable
- Design tokens are defined in `lib/data/constants.dart` (kPrimary, kRadius, etc.)
- No external state management packages — use ChangeNotifier pattern
- Navigation within pages uses setState-based screen switching (string `_screen` variable), not Flutter Navigator
- Ticket IDs follow format `MM-2026-XXX`
- `Color.withValues(alpha: ...)` is used instead of deprecated `withOpacity`
