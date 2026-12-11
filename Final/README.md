# Screen Club

A student film-club organiser plans a screening tour by choosing a country, a series, a date and a question for the audience.

## From Lab 2 to the final

Trip Atlas starts with a country catalogue and turns a destination into a personal trip. Screen Club opens on the same REST Countries directory. Each country card shows its capital and the club’s scheduled visits. A new tour stop links the country code to a TVmaze series and a dated discussion. The programme keeps existing screenings from earlier versions.

## Run

Use Flutter 3.47.3 stable, Dart 3.13.3, JDK 17 or newer and an Android SDK. Run commands from this directory. On Windows use an ASCII checkout path or the folder's short path if the analyzer fails on Cyrillic characters. The release script stages the build automatically.

```sh
flutter pub get
flutter run --dart-define=USE_FAKES=true
```

Enter **CLUB**. Open **Destinations → Kazakhstan → Plan a screening here**, choose a series and tap **Schedule discussion**. Enter a date and question, then save. The programme opens. Tap the discussion to read its series synopsis, edit or remove it. The menu opens Profile, Appearance and About.

## Real data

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

```sh
flutter analyze --no-pub
dart format --output=none --set-exit-if-changed lib test
sh tool/check_layers.sh
flutter test --no-pub --reporter expanded
```

28 offline tests cover the four features, authentication, error mapping, disk caching, adaptive layout and the complete create/edit/delete flow.

| Role | Features | Shared responsibility |
|---|---|---|
| A | Catalogue and destinations | Networking, offline reads |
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
flutter build apk --release --split-per-abi --target-platform android-arm64 --obfuscate --split-debug-info=build/releases/v1.2.0/symbols-real --dart-define=USE_FAKES=false --dart-define=APP_VERSION=1.2.0+3
```

The application ID is `kz.screenclub.mobile`. The Android manifest selects the film-frame vector in `android/app/src/main/res/drawable/club_mark.xml`. The launch background uses the same mark, with Android 12+ attributes in `values-v31/styles.xml`.

## Screens and recording

| Login | Destinations |
|---|---|
| ![Login](docs/login.png) | ![Destinations](docs/discover.png) |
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

For course submission, the pair records its actual names, contribution history and instructor approval, publishes both GitHub Releases, and verifies the final APK on a physical phone over mobile data. The screenshots in this repository come from the Android emulator.


