# Screen Club team

[Course repository](https://github.com/Asslanito/flutter-2026-Aslan/tree/main/Final) · recorded author Aslan ([@Asslanito](https://github.com/Asslanito)).

| Area | Current maintainer | Feature ownership | Responsibilities and demo |
|---|---|---|---|
| A | Aslan | Catalogue, Destinations | API client, search, cache, offline recovery, itinerary |
| B | Aslan | Programme, Profile | Mockoon CRUD, auth, storage, camera, signed builds |

The letters describe responsibility areas. Only one contributor is identifiable in the available history. At revision 22e609b, running each command from Final produced the following counts.

~~~text
git shortlog -sn HEAD
    32  Asslanito
git shortlog -sn HEAD -- .
     2  Asslanito
~~~

Recorded share for Final is 100% Aslan. No Final peer review was found in the course repository. The pair requirement (two contributors at 35% or higher, reciprocal PR reviews) remains unverified. No solo exception or instructor approval is recorded here.

## Services

- TVmaze catalogue — https://api.tvmaze.com
- Mockoon Desktop programme — http://127.0.0.1:3001 on Windows and USB with adb reverse, http://10.0.2.2:3001 on Android Emulator. Resource /screenings. [Environment](backend/mockoon.json).
- Optional destination directory — https://restcountries.conventus.de

Sign in with two nonblank demo values. No credentials are sent to the services.
