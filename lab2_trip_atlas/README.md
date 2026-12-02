# Trip Atlas
A Flutter travel planner with public country search and a personal collection of trips.
## Run
~~~sh
flutter pub get
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
~~~
For the local CRUD service, run npm install and npm start from backend. The Android emulator reaches it at 10.0.2.2:3000. The debug manifest permits cleartext only for that host.
For production, provide a working HTTPS host using --dart-define=TRIPS_HOST=your-host. This host must expose /trips and /trips/{id} with GET, POST, PUT and DELETE.
Sign in with an email and a password of eight characters. This is the assignment's fake-login option. blocked@example.org produces a rejected login.
## Architecture
- main.dart constructs concrete repositories and injects interfaces.
- core/api owns HTTP, timeouts, status mapping and JSON boundary checks.
- features/catalogue owns country search and query-specific cache.
- features/trips owns collection CRUD and the editor.
- auth, settings and profile handle session and device persistence.
## Verification
18 offline unit/widget tests cover parsing, status mapping, CRUD and Retry on both lists. flutter test --no-pub passed.
## Team
See TEAM.md for the current ownership proposal and outstanding peer workflow.
## Release verification
- [x] Application identity configured.
- [x] Version declared in pubspec.
- [x] Signing key generated outside the repository.
- [x] Secrets ignored.
- [x] Environment variables centralized.
- [x] Offline fake repositories.
- [x] Custom launcher icon.
- [x] Native splash including Android 12.
- [x] INTERNET and camera permissions declared.
- [x] About screen implemented.
- [x] Automated tests pass.
- [x] Signed demo release build and certificate verified with apksigner.
- [ ] Physical-phone installation, mobile data and permission checks.
- [ ] Two GitHub Releases and APK links.
## Remaining evidence
Hosted CRUD URL, Postman screenshots, peer PR reviews, real-phone screenshots, release publication, a keystore backup on another device and final team information need completion. docs/catalogue.postman_collection.json contains the requests to reproduce both API flows.

## Screenshots
Flutter widget-test captures use the deterministic demo repositories.
![Country list](docs/screenshot_list.png)
![Offline view](docs/screenshot_offline.png)
## Quality checks
~~~text
flutter analyze --no-pub
No issues found!
flutter test --no-pub
+18: All tests passed!
bash tool/check_layers.sh
No output
~~~

## Download
Signed APKs are available in [GitHub Releases](https://github.com/Asslanito/flutter-2026-Aslan/releases/tag/v1.0.1). Trip Atlas is labelled as an offline demo. The source review is [PR 2](https://github.com/Asslanito/flutter-2026-Aslan/pull/2).
