# Anukul

Anukul is a high-fidelity Flutter prototype for adaptive-sports movement analysis. This milestone demonstrates one focused journey for a wheelchair athlete: record a wheelchair propulsion session, review simulated movement analysis, follow a recommended drill, and track progress.

The app is intentionally a clickable product mockup. It does not request camera permission, capture video, perform pose estimation, upload data, or call a backend.

## Run the prototype

Requirements:

- Flutter stable with Dart 3.4 or newer
- Android Studio or an Android SDK with a configured emulator/device

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

The project is portrait-first and targets modern Android phones.

## Supported journey

1. Home dashboard
2. New analysis setup
3. Mock camera recording or video import
4. Simulated staged processing
5. Session result with movement score and tracking preview
6. Recommended drill and save-session feedback
7. Progress trends and session history

Home, Analyze, Progress, and Profile are available from the custom bottom navigation. Secondary controls open intentional sheets or interactive states instead of remaining inactive.

## What is simulated

- Camera preview and recording timer
- Gallery import
- Athlete detection and movement-processing stages
- Movement tracking overlay
- Score and biomechanics metrics
- Session persistence for the current app run
- Drill playback and future settings

All athlete and session values are local sample data.

## Project structure

- `lib/theme/`: shared color, spacing, radius, typography, and system UI tokens
- `lib/widgets/`: reusable buttons, cards, score ring, chart, brand mark, sheets, and interaction primitives
- `lib/screens/`: the product journey and four main destinations
- `lib/models/`: analysis and progress domain models
- `lib/data/`: replaceable mock data
- `lib/services/`: `AnalysisService` boundary and simulated implementation
- `lib/app_state.dart`: small in-memory prototype state
- `assets/`: bundled athlete media and typography

## Future integration points

Real capture should replace the behavior inside `CameraScreen` while preserving its ready-video handoff. Upload and pose analysis should be implemented behind `AnalysisService`, replacing `MockAnalysisService`. The service should return a populated `AnalysisResult`; the existing `ResultsScreen` can then render real values without being rewritten.

Persistent history can later replace `MockData` and `AnukulState` with a repository backed by an API or local database. Authentication, cloud storage, and medical or diagnostic claims are deliberately outside this prototype.
