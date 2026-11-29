# Users
Practices 13 and 14 continue the Users app from Practice 12. Browse users, inspect nested addresses, filter by city, create a user and read cached results offline.
## Run
~~~sh
flutter pub get
flutter run
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --dart-define-from-file=env/prod.json
~~~
Sign in using an email and a password of at least eight characters. The assignment uses fake sign-in. Settings contains About, dark mode and city filtering.
## Architecture
main.dart selects the repository. UsersModel takes UserRepository through its constructor. HTTP and JSON handling are under core/api. Persistent data uses secure storage, preferences and the application documents directory. Offline fake data is selected at build time.
## Release verification
- [x] Application ID kz.aslan.users.
- [x] Version 1.0.1+2 in pubspec.
- [x] Release signing configured.
- [x] Keystore and key.properties ignored.
- [x] Production environment file.
- [x] Local and staging environment files.
- [x] Offline fake mode.
- [x] About includes version, mode, environment and host.
- [x] Custom adaptive icon.
- [x] Native splash and Android 12 resources.
- [x] INTERNET and camera permissions.
- [x] APK and AAB builds succeeded.
- [ ] Physical-phone installation and mobile-data checks.
- [x] GitHub Release with arm64 APK.
- [ ] Real-phone screenshot and external key backup.
The APK certificate was verified with apksigner. keytool -printcert -jarfile does not inspect this APK's v2/v3 signing block. See docs/signing-certificate.txt.
## Quality checks
~~~text
flutter analyze --no-pub
No issues found!
flutter test --no-pub
+10: All tests passed!
dart format lib test
Formatted source; verification command is dart format --output=none --set-exit-if-changed lib test
bash tool/check_layers.sh
No output
~~~

## Download
Signed APKs are available in [GitHub Releases](https://github.com/Asslanito/flutter-2026-Aslan/releases/tag/v1.0.1). Trip Atlas is labelled as an offline demo. The source review is [PR 2](https://github.com/Asslanito/flutter-2026-Aslan/pull/2).
