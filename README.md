# Anukul

An Android-first Flutter adaptive-sports prototype with a **prepared wheelchair badminton demo** and a separate experimental live-analysis flow.

## Default demo journey

Home / Analyze → **Import a video or Record a video** → review → prepared analysis → source-video playback with synchronized landmarks → guided 60-second ready-position drill (start/pause/resume/repeat).

Every input deliberately produces the same bundled output. The selected recording is **not analyzed or uploaded**. Results replay `assets/demo/wheelchair_badminton.mp4`, not an unrelated input with misleading landmarks. Demo labels remain visible, and prepared results are not mixed into real training history.

The supplied 8.95-second sample was actually processed offline with **MediaPipe Pose Landmarker Full float16 v1**, Python MediaPipe 1.0.1. Its variable-frame-rate presentation timestamps drive the saved landmark tracks. Of 116 sampled frames, 109 yielded one pose. Right-elbow central-90% image-plane range: **66.8–168.7°**, approximately 90% usable samples. Left-arm coverage is only 22%, so the UI says limited visibility instead of presenting a trustworthy range. These are approximate 2D observations, not validated sports scores. Technique notes and the guided drill are scripted, not inferred coaching.

The fixture is `assets/demo/wheelchair_badminton.json`; `lib/data/demo_analysis.dart` deliberately accepts no input-video parameter. `lib/screens/demo_screen.dart` owns the demo flow; `lib/widgets/video_review.dart` draws its confidence-filtered overlay.

To regenerate (requires a downloaded official Pose Landmarker Full model):

```sh
python -m venv .venv-demo
.venv-demo/bin/pip install mediapipe==1.0.1 opencv-python-headless==5.0.0.93
.venv-demo/bin/python scripts/prepare_demo.py assets/demo/wheelchair_badminton.mp4 --model /path/to/pose_landmarker_full.task --output assets/demo/wheelchair_badminton.json
```

## Athlete profile

Profile → Athlete profile offers optional **multi-select impairment groups** and a separate, single known badminton sport class (WH1, WH2, SL3, SL4, SU5, SH6). Selections persist locally across app restarts and can be edited or cleared. Old saved profiles default to no selections. Delete local training data also removes this information.

The [current IPC overview](https://www.paralympic.org/classification), checked 20 September 2026, lists **seven groups**, not 100 universal disability codes; older material lists ten types. [IPC badminton guidance](https://www.paralympic.org/news/sport-week-classification-para-badminton) describes the separate sport classes. This is self-reported context, not official classification, eligibility determination, or a diagnosis. The demo and current measurement/drill logic do not adapt to these selections. Do not claim comprehensive disability coverage or validated personalized coaching.

## Run

Use Flutter 3.47 or newer, JDK 17, and the Android SDK. Android 7 / API 24 is the minimum.

```sh
flutter pub get
flutter analyze
flutter test
flutter run -d <android-device-id>
flutter build apk --debug
```

APK: `build/app/outputs/flutter-apk/app-debug.apk`. Build outputs stay ignored by Git. Debug signing is for development, not a Play Store release. Web is a UI preview only; real capture and inference require Android.

## Retained experimental live journey (separate from demo)

1. Select manual/sports wheelchair, the camera-facing arm, comfortable/limited movement, and trunk support. Missing/prosthetic/covered arm landmarks are explicitly unsupported, not guessed.
2. Record or import a **10–20 second comfortable propulsion reference**. Supported files are 5–25 seconds. Keep one athlete and the selected shoulder, elbow and wrist visible from a stationary side-view camera.
3. Review the clip, run actual on-device MediaPipe inference, and inspect its tracking overlay. Accept the reference only if the recording represents your comfortable, familiar movement.
4. Record a comparable training clip. View measured elbow angles, observed cycles, recording coverage and reference-relative notes.
5. Save the session and review real history. Profile/reference/session metadata and saved video copies persist locally. Changing the setup invalidates the active reference. Delete local training data from Profile; gallery originals are untouched.

No account, backend, upload, trained-from-scratch model, SAM 2 or runtime coach is required. Audio capture is disabled. Imported clips are played muted. Saved data is in the app documents directory; unsaved captures/imports may remain in app cache. Cloud backup is disabled in the manifest.

## Experimental live flow: what is real—and what is not

- **Real:** camera recording, gallery import/recovery, decoding, MediaPipe landmarks, synchronized selected-arm overlay, measured results, personal reference comparison, saving and history.
- **Research heuristics:** motion-cycle detection and descriptive feedback. These are transparent rules, not a trained coaching model or clinically validated recommendations.
- **Illustrative only:** the bundled athlete hero image and processing animation. They are never used as analysis inputs or presented as the athlete's recording.
- The court-chair illustration is `assets/images/wheelchair_court.png`; generation method and final prompt are in `assets/images/README.md`. The redesign reuses the existing cream/forest design system rather than introducing a separate visual style.
- **Not implemented:** adaptive equipment segmentation, disability identification, sport eligibility, 3D anatomical ROM, bilateral symmetry, forces, strain/injury prediction, validated technique scores or multi-sport coaching.

The generic pretrained pose model has **not been fine-tuned or validated for wheelchair athletes**. A short reference observes movement; it does not establish maximum ability or a safe movement envelope. Do not use this prototype for medical decisions or instructions to push beyond comfortable movement.

## Architecture

| Location | Responsibility |
| --- | --- |
| `lib/theme`, `lib/widgets` | Shared cream/forest design, buttons, choices, video and measured overlays |
| `lib/screens` | Preferences → reference → capture/import → processing → results → history |
| `lib/models/analysis_result.dart` | Functional profile, timed pose frames and serializable measurements |
| `lib/services/analysis_service.dart` | Replaceable inference interface and Android method/event channels |
| `android/.../PoseVideoAnalyzer.kt` | Background video decoding and MediaPipe VIDEO-mode inference |
| `lib/services/propulsion_analyzer.dart` | Confidence gates, pixel-correct 2D elbow angles, cycle estimates and reference comparison |
| `lib/app_state.dart` | Local JSON state, app-owned saved video copies, reference invalidation |

## Measurement rules

The native layer samples at 10 Hz, at up to 640 px, using the CPU and bundled Pose Landmarker Lite float16 v1 model. It looks for up to two people; ambiguous multi-person frames are excluded. Only the selected shoulder/elbow/wrist are used. Both landmark visibility and presence must be ≥0.65, with coordinates inside the image.

Results require ≥70% usable frames, ≥35 valid samples, ≥12° of observable elbow excursion and ≥2 complete low→high→low elbow cycles. Cycles reset across tracking gaps. Cycle-time variation is coefficient of variation and requires ≥4 cycles and ≥85% coverage. These are prototype signal-quality thresholds—not validated athletic or medical cutoffs. Elbow cycles are **not** wheel-contact push events. Reported low/high angles are the 5th/95th percentiles, not absolute anatomical ROM. The comparison tolerance is 8°; matching setup and viewpoint remain essential.

## Integration and data roadmap

Keep the same UI/result model while replacing `AnalysisService` with a refined on-device model or a consent-based API implementation. The current pose model estimates a fixed landmark schema; missing detection does not identify missing anatomy.

Evaluate first using wheelchair-specific research such as [WheelPose](https://arxiv.org/abs/2404.17063), subject to its data/license limitations, plus consented videos from intended users. Collect diverse chairs, body shapes, supports, views and limb differences. Have qualified adaptive-sports/biomechanics specialists annotate and validate measurements and feedback during development; users need not have a coach. Split evaluation by **athlete**, not random frames. Only add new movements or learned feedback after independent validation. Pose datasets alone do not supply correct technique labels.

## Upstream references

- [MediaPipe Android Pose Landmarker](https://developers.google.com/edge/mediapipe/solutions/vision/pose_landmarker/android)
- [Model overview and model card](https://developers.google.com/edge/mediapipe/solutions/vision/pose_landmarker)
- [Flutter camera lifecycle/permission guidance](https://pub.dev/packages/camera)
- [Image picker Android recovery guidance](https://pub.dev/packages/image_picker)

Pinned Android dependency: `com.google.mediapipe:tasks-vision:0.10.35`.
Bundled model: `android/app/src/main/assets/pose_landmarker_lite.task`, downloaded from Google's [versioned model artifact](https://storage.googleapis.com/mediapipe-models/pose_landmarker/pose_landmarker_lite/float16/1/pose_landmarker_lite.task).
SHA-256: `59929e1d1ee95287735ddd833b19cf4ac46d29bc7afddbbf6753c459690d574a`.

## Tests

Verified on 20 September 2026: dependency resolution, `flutter analyze` (no issues), unit/widget tests including profile persistence, multi-selection, fixed fixture, drill controls and large text. The prepared-demo Android integration test passes on an API 35 emulator: processing → results → actual bundled video playback → landmark painter → guided drill start/pause. Run it with `flutter test integration_test/demo_smoke_test.dart -d <android-device-id>`.

Earlier live-mode validation passed two native Android integration tests using Google's public `pose_world_landmarks.mp4` clip (not bundled and not a wheelchair validation dataset): actual inference and invalid-file handling. Physical-device camera/picker behavior and accuracy on consented wheelchair videos still require validation.

Unit/widget tests cover geometry, confidence failures, missing joints, ambiguous people, stationary/short videos, gaps, setup compatibility, serialization, save idempotence, navigation and enlarged text.

`integration_test/pose_smoke_test.dart` exercises the **actual native model**, not a mock. Supply a 5–25 second human video in the Android app's readable storage:

```sh
flutter test integration_test/pose_smoke_test.dart -d <android-device-id> \
  --dart-define=POSE_TEST_VIDEO=/data/user/0/com.anukul.app/cache/pose-smoke.mp4
```

This smoke test proves inference/decoding works, not wheelchair-sport accuracy. Before any athlete-facing deployment, test real-device recording/import permissions, orientation, cancellation and persistence, then validate representative consented wheelchair recordings against expert annotations.
