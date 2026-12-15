# Screen Club

A student film-club organiser plans a screening tour by choosing a country, a series, a date and a question for the audience.

[Быстрый запуск перед защитой](docs/DEFENCE-RU.md) · [Разбор кода](docs/Screen-Club-RU.md)

**Windows with local release files.** Open DEMO.cmd. Choose 1 for Android Emulator with Mockoon, 2 for an offline emulator, or 3 for a USB arm64 phone with Mockoon. Download the APK for your mode from [v1.3.0](https://github.com/Asslanito/flutter-2026-Aslan/releases/tag/v1.3.0) into Final/build/releases/v1.3.0/ without renaming it. A fresh checkout can use the Flutter commands below. Install one variant at a time. All variants share the same application ID.

Discover searches TVmaze. Programme stores the club’s discussions in Mockoon. The optional Destinations section groups screenings by country. Each screening links a series ID, a date and an audience question.

## Run with Mockoon Desktop

Use Flutter 3.47.3 stable, Dart 3.13.3, JDK 17 or newer and an Android SDK. Run commands from this directory. On Windows use an ASCII checkout path or the folder's short path if the analyzer fails on Cyrillic characters. The release script stages the build automatically.

Install [Mockoon Desktop](https://mockoon.com/download/) if needed. Press **Ctrl+O**, open [backend/mockoon.json](backend/mockoon.json), select **Screen Club** and click the green **▶**. Leave it running. Check [GET /screenings](http://127.0.0.1:3001/screenings) on the computer. An empty list is valid. Start an Android emulator and run

```sh
flutter pub get
dart tool/check_mockoon.dart
flutter run --dart-define=USE_FAKES=false
```

The check creates, reads, edits and deletes a temporary screening on the computer. Open **Logs** in Mockoon to see the requests. For an offline demo only, use `flutter run --dart-define=USE_FAKES=true`. This bypasses Mockoon.

Enter any nonblank demo login and password. Both are checked locally and discarded. Choose a series in **Discover** and tap **Schedule discussion**. Enter a date and question, then save. The programme opens. Tap the discussion to read its series synopsis, edit or remove it. The menu opens Destinations and Profile. Profile includes Appearance and About. To plan a tour visit, use **Destinations → Kazakhstan → Plan a screening here**.

## Optional CLI alternative and device setup

Skip the CLI if Desktop is already serving port 3001.

```sh
npx --yes --package=@mockoon/cli@9.10.0 mockoon-cli start --data backend/mockoon.json --hostname 127.0.0.1 --disable-admin-api
flutter run --dart-define=USE_FAKES=false
```

Run the commands in separate terminals. Android emulators reach the host through `10.0.2.2:3001`. For a USB-connected Android device, use `adb reverse tcp:3001 tcp:3001` and `--dart-define=CRUD_URL=http://127.0.0.1:3001`. For a standalone phone on mobile data, supply the pair's reachable HTTPS Mockoon deployment with `--dart-define=CRUD_URL=https://your-host`. The programme is shared across club members. Demo credentials operate the local session gate. Mockoon keeps its data bucket for the server process lifetime. Fake discussions last for the app process lifetime.

The [Postman collection](backend/screen-club.postman_collection.json) exercises the country directory, series search and programme CRUD. The v1.2 run passed nine assertions across seven HTTP requests. [Catalogue report](docs/postman-catalogue.png) · [Programme report](docs/postman-programme.png).

The destination directory uses the same `API_HOST` setting as Trip Atlas and caches all countries in `countries.json`. Search by country, region or code. Countries and series have independent caches.

Search once online, disconnect, then retry the same query. The banner identifies the cached query and its age. On a cold offline launch the default discovery screen can show the last successful query. The programme displays its connection error until a successful retry.

## Architecture

1. Feature screens read ChangeNotifiers and send them user actions.
2. Notifiers own list state and depend on repository interfaces.
3. The composition root chooses deterministic fakes or HTTP and device repositories.
4. The API client maps transport, status and JSON failures. An expired session resets the navigator.
5. Secure storage holds the token, preferences hold theme and avatar path, and separate timestamped files hold country and series data.

## Verification

On Windows with Git Bash, run .\tool\verify.ps1 after fetching dependencies. It uses a temporary ASCII path for the analyzer. The following commands also work in an ASCII checkout.

```sh
flutter analyze --no-pub
dart format --output=none --set-exit-if-changed .
sh tool/check_layers.sh
flutter test --no-pub --reporter expanded
```

32 offline tests cover the four features, authentication, error mapping, disk caching, adaptive layout and the complete create/edit/delete flow.

| Role | Features | Shared responsibility |
|---|---|---|
| A · Aslan | Catalogue and destinations | Networking, offline reads |
| B · Aslan | Programme and profile | Storage, auth and releases |

[Decisions](docs/decisions.md) · [Team record](TEAM.md) · [Proposal](PROPOSAL.md) · [Release notes](docs/release-notes.md)

## Android release

On Windows run the commands below. Only new distributors should generate a key. Existing maintainers must reuse their original key with the SigningConfig parameter. Keep a private backup of both before distributing an APK. Future versions of this application use the same key. The script stops if a signing file already exists.

```powershell
# .\tool\prepare_signing.ps1  # first distribution only
.\tool\release.ps1 -SigningConfig .\android\key.properties
# For a reachable HTTPS mock server, pass -CrudUrl and -Environment.
```

The build script reads the version from pubspec, uses `--target-platform android-arm64 --release --obfuscate --split-debug-info`, and produces fake and real APKs for arm64 and x64 plus an arm64 USB APK, separate symbol archives and a source snapshot under `build/releases/v<version>/`. To build one final variant manually:

```sh
flutter build apk --release --split-per-abi --target-platform android-arm64 --obfuscate --split-debug-info=build/releases/v1.3.0/symbols-real --dart-define=USE_FAKES=false --dart-define=APP_VERSION=1.3.0+4
```

The application ID is `kz.screenclub.mobile`. The Android manifest selects the film-frame vector in `android/app/src/main/res/drawable/club_mark.xml`. The launch background uses the same mark, with Android 12+ attributes in `values-v31/styles.xml`.

## Screens and recording

| Login | Discover |
|---|---|
| ![Login](docs/login.png) | ![Discover](docs/discover.png) |
| Programme | Release information |
| ![Programme](docs/programme.png) | ![About](docs/screenshot_about_release.png) |

[Country card and itinerary](docs/destination.png) · [Two-minute Android demonstration](docs/demo.mp4)

## Product and quality checklist

- [x] F1 — four feature directories and owner roles
- [x] F2 — login, destinations, country itinerary, discovery, series, form, programme, discussion, profile, appearance and About
- [x] F3 — persistent session, sign-out and 401 gate
- [x] F4 — debounced server query
- [x] F5 — tested screening-to-series join
- [x] F6 — responsive panels on two screens, dark mode and scalable text
- [x] F7 — loading, empty, retry, data, validation and destructive confirmation
- [x] F8 — TVmaze search and Mockoon CRUD
- [x] F9 — timestamped catalogue cache and honest programme errors
- [x] F10 — typed failures and contextual recovery
- [x] F11 — deterministic fake demo
- [x] F12 — offline feature and auth-gate tests
- [x] F13 — formatting, static analysis and layer check
- [x] F14 — thirteen decisions with owners and alternatives

## Release evidence

- **F15** · [Milestone v1.0.0](https://github.com/Asslanito/flutter-2026-Aslan/releases/tag/v1.0.0) · [Final v1.3.0](https://github.com/Asslanito/flutter-2026-Aslan/releases/tag/v1.3.0). See [release notes](docs/release-notes.md) for APK selection.
- **F16** · App identity, launcher icon, splash screen, signed obfuscated APKs and per-mode symbol archives. Keep signing credentials and symbols private.
- **F17** · The About screenshot was captured on the Android emulator. A physical phone on mobile data still needs verification. USB reverse routes only Mockoon through the computer.
- **F18** · Screens above, [discussion detail](docs/discussion.png), [recording](docs/demo.mp4), [decisions](docs/decisions.md) and build instructions.

The [team record](TEAM.md) and [proposal](PROPOSAL.md) distinguish documented work from pending instructor and pair evidence.
