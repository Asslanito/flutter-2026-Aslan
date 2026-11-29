# Practice 13
The starting tree from Practice 12 already grouped code by feature. Its generated counter test still called MyApp and failed to compile. The first missing arrange step in a model that constructs its own repository is injecting a failing fake.

An extracted widget can be const and has its own element and rebuild scope. A widget test can pump it directly and DevTools can identify it by class name.

## Numeric latitude reproduction
User 1 arrived with address.geo.lat equal to the number -37.3159. The wire contract requires a string.
~~~
00:00 +0: loading C:/Users/Aslan/Desktop/4course/Ads/flutter_course/users/test/fixtures/print_trace.dart
00:00 +0: capture the original unhandled latitude error
00:00 +0 -1: capture the original unhandled latitude error [E]
  type 'double' is not a subtype of type 'String' in type cast
  package:users_api_practice12/features/users/geo.dart 9:35       new Geo.fromJson
  package:users_api_practice12/features/users/address.dart 23:14  new Address.fromJson
  package:users_api_practice12/features/users/user.dart 37:24     new User.fromJson
  testixtures\planted_lat.dart 17:26                            BrokenLatitude.getAll
  
00:00 +0 -1: Some tests failed.

Failing tests:
  C:/Users/Aslan/Desktop/4course/Ads/flutter_course/users/test/fixtures/print_trace.dart: capture the original unhandled latitude error
~~~
The message identifies the invalid cast. The first project frame is Geo.fromJson at geo.dart line 9, column 35. UsersModel.load awaited BrokenLatitude.getAll, which awaited a future before calling User.fromJson → Address.fromJson → Geo.fromJson. The test runner folds the asynchronous caller in this output. Geo enforces the field contract, while HttpUserRepository maps the malformed input to a screen-safe BadResponseException.
