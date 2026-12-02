# Malformed country investigation
The deliberately invalid country had population equal to the string "unknown". The model requires num. The boundary raised BadResponseException with detail "country: population must be num".
~~~
00:00 +0: loading C:/Users/Aslan/Desktop/4course/Ads/flutter_course/trip_atlas/test/trace_capture.dart
00:00 +0: malformed country population
00:00 +0 -1: malformed country population [E]
  Instance of 'BadResponseException'
  package:trip_atlas/core/api/json_fields.dart 7:3         field
  package:trip_atlas/features/catalogue/country.dart 24:7  new Country.fromJson
  test	race_capture.dart 7:13                             main.<fn>
  
00:00 +0 -1: Some tests failed.

Failing tests:
  C:/Users/Aslan/Desktop/4course/Ads/flutter_course/trip_atlas/test/trace_capture.dart: malformed country population

~~~
The first own frame is field in core/api/json_fields.dart, line 7 column 3. Country.fromJson called it at country.dart line 24 column 7. CatalogueModel catches ApiException to expose an error state.
The normal suite contains the regression "country rejects incorrect population type". test/trace_capture.dart intentionally reproduces the failure when explicitly invoked.

Stack locations above describe the captured revision before the final comment cleanup.
