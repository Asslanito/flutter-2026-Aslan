# Package review

Metadata retrieved from the pub.dev API on 2026-11-29. Platform tags and points reflect the package listing at retrieval, while release dates refer to the locked version.

| Package | Locked version | Publisher | Release date | Platforms | Points | Direct dependencies |
| --- | --- | --- | --- | --- | --- | --- |
| [provider](https://pub.dev/packages/provider/versions/6.1.5+1) | 6.1.5+1 | dash-overflow.net | 2025-08-19 | android, ios, windows, linux, macos, web | 150 | collection, flutter, nested |
| [shared_preferences](https://pub.dev/packages/shared_preferences/versions/2.5.6) | 2.5.6 | flutter.dev | 2026-10-05 | android, ios, windows, linux, macos, web | 160 | flutter, shared_preferences_android, shared_preferences_foundation, shared_preferences_linux, shared_preferences_platform_interface, shared_preferences_web, shared_preferences_windows |
| [http](https://pub.dev/packages/http/versions/1.6.0) | 1.6.0 | dart.dev | 2025-11-10 | android, ios, windows, linux, macos, web | 160 | async, http_parser, meta, web |
| [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage/versions/11.2.0) | 11.2.0 | steenbakker.dev | 2026-09-16 | android, ios, windows, linux, macos, web | 160 | flutter, flutter_secure_storage_darwin, flutter_secure_storage_linux, flutter_secure_storage_platform_interface, flutter_secure_storage_web, flutter_secure_storage_windows, meta |
| [image_picker](https://pub.dev/packages/image_picker/versions/1.2.4) | 1.2.4 | flutter.dev | 2026-10-06 | android, ios, windows, linux, macos, web | 160 | flutter, image_picker_android, image_picker_for_web, image_picker_ios, image_picker_linux, image_picker_macos, image_picker_platform_interface, image_picker_windows |
| [path_provider](https://pub.dev/packages/path_provider/versions/2.1.6) | 2.1.6 | flutter.dev | 2026-06-15 | android, ios, windows, linux, macos | 160 | flutter, path_provider_android, path_provider_foundation, path_provider_linux, path_provider_platform_interface, path_provider_windows |
| [permission_handler](https://pub.dev/packages/permission_handler/versions/12.0.1) | 12.0.1 | baseflow.com | 2025-07-03 | android, ios, windows, web | 160 | flutter, meta, permission_handler_android, permission_handler_apple, permission_handler_html, permission_handler_windows, permission_handler_platform_interface |
| [url_launcher](https://pub.dev/packages/url_launcher/versions/6.3.3) | 6.3.3 | flutter.dev | 2026-10-02 | android, ios, windows, linux, macos, web | 160 | flutter, url_launcher_android, url_launcher_ios, url_launcher_linux, url_launcher_macos, url_launcher_platform_interface, url_launcher_web, url_launcher_windows |
| [package_info_plus](https://pub.dev/packages/package_info_plus/versions/10.2.2) | 10.2.2 | fluttercommunity.dev | 2026-10-01 | android, ios, windows, linux, macos, web | 150 | clock, ffi, flutter, flutter_web_plugins, http, meta, package_info_plus_platform_interface, path, web, win32 |
| [flutter_lints](https://pub.dev/packages/flutter_lints/versions/6.0.0) | 6.0.0 | flutter.dev | 2025-05-27 | android, ios, windows, linux, macos, web | 160 | lints |
| [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons/versions/0.14.4) | 0.14.4 | fluttercommunity.dev | 2025-06-10 | android, ios, windows, linux, macos | 150 | args, checked_yaml, cli_util, image, json_annotation, path, yaml |
| [flutter_native_splash](https://pub.dev/packages/flutter_native_splash/versions/2.4.8) | 2.4.8 | jonhanson.net | 2026-05-29 | android, ios, web | 150 | xml, args, html, meta, path, yaml, image, flutter, ansicolor, universal_io, flutter_web_plugins |

Flutter and flutter_test come from the installed Flutter SDK. The packages above were selected for state delivery, storage, HTTP, device integration and repeatable asset generation, and the locked versions pass the project checks. permission_handler is pinned to 12.0.1 to match Android SDK 36.

## Selection verdicts
- provider supplies observable state with the API used throughout the course.
- shared_preferences persists non-sensitive settings with asynchronous access.
- http supplies injectable clients and MockClient testing.
- flutter_secure_storage stores the sign-in token in platform-protected storage.
- image_picker supplies camera and gallery selection and supports cancellation.
- path_provider locates persistent application documents.
- permission_handler supports camera permission statuses and app settings.
- url_launcher opens HTTPS map links with a checked result.
- package_info_plus reads the installed version and build number.
- flutter_lints supplies baseline analysis rules.
- flutter_launcher_icons generates platform launcher assets.
- flutter_native_splash generates startup resources including Android 12.
