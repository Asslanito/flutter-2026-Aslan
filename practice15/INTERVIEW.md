# Interview preparation

## 1. What is a widget?

A widget describes a piece of interface. CountryTile in trip_atlas/lib/features/catalogue/country_tile.dart describes one country row. Flutter keeps element state across matching widget types and keys.

## 2. StatelessWidget and StatefulWidget

A StatefulWidget delegates mutable local state to a State object. TripForm in trip_atlas/lib/features/trips/trip_form.dart owns text controllers and unsaved changes. A StatelessWidget can still rebuild when a provider dependency changes.

## 3. Why const?

A const constructor allows an immutable instance to be created at compile time. Users uses const loading and error widgets in users/lib/features/users/widgets. Reusing that instance helps Flutter skip redundant widget updates.

## 4. What does setState do?

setState marks the element for rebuilding after a synchronous mutation. TripForm calls it when the selected date changes. Async work belongs outside its callback.

## 5. Why dispose controllers?

Controllers own listeners and other resources. TripForm disposes its field controllers in dispose. Creating them inside build would also lose typed state on rebuilds.

## 6. How does navigation return data?

A pushed route returns a Future completed when it is popped. TripForm returns the saved Trip and TripsScreen checks the result. The caller checks mounted before using its context after the await.

## 7. How do you validate a form?

A validator returns an error string or null. The warmup form keeps reusable validators in warmups/form/lib/validation.dart. Validation is run before a save request starts.

## 8. Why check mounted?

A widget can disappear while an asynchronous operation is pending. TripForm checks mounted before showing an error or returning the saved item. ChangeNotifier models instead handle their own lifecycle without BuildContext.

## 9. Why a repository?

A repository defines the data operations needed by a feature. TripRepository in trip_atlas/lib/features/trips/trip_repository.dart has real and fake implementations. Injecting the interface lets tests control failures without networking.

## 10. watch, read and select

watch subscribes to provider changes, read obtains the value without subscribing, and select subscribes to a selected value. CatalogueScreen watches its model and TripBadge selects the trip count. Read is used in event callbacks so unrelated updates do not create subscriptions there.

## 11. How does ChangeNotifier update the screen?

notifyListeners informs registered listeners that observable state changed. CatalogueModel updates loading and error around its repository call. A request counter prevents an obsolete request from replacing a newer search.

## 12. Future and async/await

A Future represents a value or failure available later. ApiClient awaits an HTTP response in trip_atlas/lib/core/api/api_client.dart. Await releases execution while the operation proceeds but does not create a background isolate.

## 13. How do you map HTTP errors?

HTTP status is checked before the body is decoded. ApiClient maps 401, 404 and server failures to typed exceptions. A malformed error response therefore cannot hide the actual HTTP failure.

## 14. JSON int versus double

JSON numbers may decode as int or double. Trip reads budget as num and calls toDouble in trip_atlas/lib/features/trips/trip.dart. Casting an integer JSON value directly to double can throw even when the value is numerically valid.

## 15. What belongs in secure storage?

A persisted sign-in token belongs in platform secure storage. SecureStore in trip_atlas/lib/core/storage/secure_store.dart owns its reads and writes. The collection ApiClient adds the authorization header so screens never handle tokens.

## 16. How does offline cache work?

The catalogue repository saves the last successful query result in the documents directory. CountryCache associates the saved items with their query. A failed request for a different query therefore cannot display unrelated cached results.

## 17. How do fakes help tests?

A fake implements the repository interface with predictable data and failures. FakeTripRepository supports full CRUD in memory. The same contracts let the app run with USE_FAKES during an offline defence.

## 18. What is a widget test?

A widget test builds an interface in the Flutter test environment and interacts with it. The list tests in trip_atlas/test/features/app_test.dart tap Retry after an offline error. They check rendered behavior without an emulator.

## 19. How do build environments work?

Compile-time defines select API hosts and fake repositories. Env in trip_atlas/lib/core/env.dart owns those variable names. A runtime developer preference requires separate mutable state because a compile-time constant cannot change after compilation.

## 20. What does release signing prove?

Signing binds an Android package to a certificate. The Android Gradle file loads the private signing configuration from an ignored key.properties file. Future updates must use the appropriate signing identity and a higher version code.

## Bug story for rehearsal
The release build failed at checkReleaseAarMetadata. The diagnostic showed that the permission plugin required Android SDK 37 while the project used SDK 36. Pinning the compatible plugin version aligned the dependency with the installed toolchain. The habit is to read the first failing task and its dependency requirement before changing the app code.

## Design decision for rehearsal
Repositories receive their dependencies through constructors. This allows MockClient to produce 404 and malformed JSON responses in a test. Constructing the HTTP client inside a model would couple state tests to external I/O.

## Next project
Start the catalogue and collection against fake repositories, then verify the real response shapes before implementing the forms. Add lifecycle and form-navigation tests as soon as the first screen works. Personal reflection and spoken timing should be recorded after an independent rehearsal.
