# Screen Club

A student film-club organiser finds a series and schedules a discussion with a question for the group.

## Run

Use Flutter 3.47.3 stable, Dart 3.13.3, JDK 17 or newer and an Android SDK. Run commands from this directory. On Windows use an ASCII checkout path or the folder's short path if the analyzer fails on Cyrillic characters. The release script stages the build automatically.

```sh
flutter pub get
flutter run --dart-define=USE_FAKES=true
```

Enter **CLUB**. Open a series in Discover, tap **Schedule discussion**, enter a date and question, then save. The programme opens. Tap the discussion to read its series synopsis, edit or remove it. The menu opens Profile, Appearance and About.

## Real data

```sh
npx --yes --package=@mockoon/cli@9.10.0 mockoon-cli start --data backend/mockoon.json --hostname 127.0.0.1 --disable-admin-api
flutter run --dart-define=USE_FAKES=false
```

Run the commands in separate terminals. Android emulators reach the host through `10.0.2.2:3001`. For a USB-connected Android device, use `adb reverse tcp:3001 tcp:3001` and `--dart-define=CRUD_URL=http://127.0.0.1:3001`. For a standalone phone on mobile data, supply the pair's reachable HTTPS Mockoon deployment with `--dart-define=CRUD_URL=https://your-host`. The programme is shared across club members. Demo credentials operate the local session gate. Mockoon keeps its data bucket for the server process lifetime. Fake discussions last for the app process lifetime.

The [Postman collection](backend/screen-club.postman_collection.json) exercises both resources. The recorded Newman run passed seven assertions across six HTTP requests. [Catalogue report](docs/postman-catalogue.png) · [Programme report](docs/postman-programme.png).

Search once online, disconnect, then retry the same query. The banner identifies the cached query and its age. On a cold offline launch the default discovery screen can show the last successful query. The programme displays its connection error until a successful retry.

## Architecture

1. Feature screens read ChangeNotifiers and send them user actions.
2. Notifiers own list state and depend on repository interfaces.
3. The composition root chooses deterministic fakes or HTTP and device repositories.
4. The API client maps transport, status and JSON failures. An expired session resets the navigator.
5. Secure storage holds the token, preferences hold theme and avatar path, and a timestamped file holds catalogue data.

## Verification

```sh
flutter analyze --no-pub
dart format --output=none --set-exit-if-changed lib test
sh tool/check_layers.sh
flutter test --no-pub --reporter expanded
```

23 offline tests cover the three features, authentication, error mapping, disk caching, adaptive layout and the complete create/edit/delete flow.

| Role | Features | Shared responsibility |
|---|---|---|
| A | Catalogue | Networking, offline reads |
| B | Programme and profile | Storage, auth and releases |

[Decisions](docs/decisions.md) · [Team template](TEAM.md) · [Proposal](PROPOSAL.md) · [Release notes](docs/release-notes.md)

## Android release

On Windows run the commands below. The first creates a local signing key and password file. Keep a private backup of both before distributing an APK. Future versions of this application use the same key. The script stops if a signing file already exists.

```powershell
.\tool\prepare_signing.ps1
.\tool\release.ps1
# For a reachable HTTPS mock server, pass -CrudUrl and -Environment.
```

The build script reads the version from pubspec, uses `--target-platform android-arm64 --release --obfuscate --split-debug-info`, and produces fake and real APKs, separate symbol archives and a source snapshot under `build/releases/v<version>/`. To build one final variant manually:

```sh
flutter build apk --release --split-per-abi --target-platform android-arm64 --obfuscate --split-debug-info=build/releases/v1.1.0/symbols-real --dart-define=USE_FAKES=false --dart-define=APP_VERSION=1.1.0+2
```

The application ID is `kz.screenclub.mobile`. The Android manifest selects the film-frame vector in `android/app/src/main/res/drawable/club_mark.xml`. The launch background uses the same mark, with Android 12+ attributes in `values-v31/styles.xml`.

## Screens and recording

| Login | Discover |
|---|---|
| ![Login](docs/login.png) | ![Discover](docs/discover.png) |
| Programme | Release information |
| ![Programme](docs/programme.png) | ![About](docs/screenshot_about_release.png) |

[Two-minute Android demonstration](docs/demo.mp4)

## Product and quality checklist

- [x] F1 — three feature directories and owner roles
- [x] F2 — login, discovery, series, form, programme, discussion, profile, appearance and About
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
- [x] F14 — twelve decisions with owners and alternatives

For course submission, the pair records its actual names, contribution history and instructor approval, publishes both GitHub Releases, and verifies the final APK on a physical phone over mobile data. The screenshots in this repository come from the Android emulator.


