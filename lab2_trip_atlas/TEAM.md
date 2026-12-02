# Team record
## Owners
Aslan is the current local author. A partner and reviewers have not been identified.
| Area | Proposed owner | Reviewer |
| --- | --- | --- |
| Catalogue and core/api | Aslan | Pending |
| Trips, auth and storage | Pending partner | Aslan |
| Settings and profile | Aslan | Pending |
| Tests and release | Shared after partner confirmation | Pending |
## Workflow
The local implementation was prepared on main. Peer-reviewed pull requests and a two-person contribution history remain outstanding.
## Contributions
Run git shortlog -sn before defence. This draft contains no claimed partner contributions.
## Decisions
- Travel planning was selected from the assignment's suggested domains.
- The verified catalogue is https://restcountries.conventus.de using the REST Countries v3.1 shape.
- A json-server mock is included under backend. Its development URL is http://10.0.2.2:3000 on Android emulators.
- Production requires an HTTPS CRUD service, supplied using TRIPS_HOST.
- Fake login accepts an email and an eight-character password. blocked@example.org exercises rejection.
- Offline defence uses USE_FAKES=true and keeps collection data in memory for that session.
- Settings and profile paths use preferences, and tokens use secure storage.
- Signed demo APKs are labelled demo because the production CRUD host is still unconfigured.
