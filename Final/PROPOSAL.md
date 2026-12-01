# Screen Club
A student film-club organiser finds a series and schedules a discussion with a question for the group.

| Feature | Owner | Screens |
|---|---|---|
| Catalogue | A | Search TVmaze, inspect a show, start a screening proposal. Loading, empty, retry, results and dated offline results. |
| Programme | B | Club programme, screening details, create/edit form. Empty programme opens discovery. Confirm removal. |
| Profile | B | Demo login, device profile, settings and About. Restore the session on launch. |

TVmaze at https://api.tvmaze.com supplies Show(id, name, genres[], network?.name, summary?). Mockoon at http://10.0.2.2:3001 stores Screening(id, showId, showName, day, question). A screening resolves its show by ID for the detail view.

Secure storage holds the demo session. Preferences hold the theme and local avatar path. Timestamped JSON files hold recent catalogue queries. The camera captures the organiser's avatar.

A demos discovery and offline recovery. B demos scheduling, login and preferences. If TVmaze is unavailable, the last successful query is readable offline. If the local backend is unreachable, the programme provides retry and the offline demonstration uses deterministic fakes.

Instructor approval and team identities must be recorded by the pair.
