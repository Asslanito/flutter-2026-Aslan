# Screen Club
A student film-club organiser plans an international screening tour, from the host country to the series, date and audience question.

| Feature | Owner | Screens |
|---|---|---|
| Destinations | A | Search the Trip Atlas country directory, inspect the capital and programme of visits, and schedule a screening in that country. Loading, empty, error, results and offline cache. |
| Catalogue | A | Search TVmaze, inspect a show, start a screening proposal. Loading, empty, retry, results and dated offline results. |
| Programme | B | Club programme, screening details, create/edit form. Empty programme opens discovery. Confirm removal. |
| Profile | B | Demo login, device profile, settings and About. Restore the session on launch. |

TVmaze at https://api.tvmaze.com supplies Show(id, name, genres[], network?.name, summary?). Mockoon at http://10.0.2.2:3001 stores Screening(id, showId, showName, day, question, countryCode?, countryName?). A screening resolves its show by ID for the detail view.

The Lab 2 REST Countries host supplies Country(cca3, name.common, region, capital?). Screen Club links visits by country code. Earlier screenings without a destination remain accessible in Programme.

Secure storage holds the demo session. Preferences hold the theme and local avatar path. Separate timestamped JSON files hold the country directory and the last successful series search. The camera captures the organiser's avatar.

A demos discovery and offline recovery. B demos scheduling, login and preferences. If TVmaze is unavailable, the last successful query is readable offline. If the local backend is unreachable, the programme provides retry and the offline demonstration uses deterministic fakes.

Instructor approval and team identities must be recorded by the pair.
