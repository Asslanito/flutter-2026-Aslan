# Screen Club · proposal

A student film-club organiser chooses a series, sets a screening date and prepares a discussion question for the audience.

| Feature · area | Screen | Behaviour and states |
|---|---|---|
| Profile · B | Login | Restore session, validate demo credentials, show failures or open Discover. |
| Catalogue · A | Discover | Search TVmaze. Loading, results, empty, retry and dated offline results. |
| Catalogue · A | Series details | Read the synopsis or fallback text and schedule a discussion. |
| Programme · B | New or edit discussion | Validate date and question, disable during save, retry on failure. |
| Programme · B | Programme | Loading, dated list, empty with discovery action, server error with retry. |
| Programme · B | Discussion details | Join the series by ID, show loading or retry, edit or confirm removal. |
| Destinations · A | Destinations | Find a country. Loading, data, cached, empty and error states. |
| Destinations · A | Country itinerary | Show local screenings, empty or retry, then plan a visit. |
| Profile · B | Profile | Capture a portrait or show a placeholder, handle cancellation, confirm logout. |
| Profile · B | Appearance | Choose system, light or dark, show the stored selection or an error. |
| Profile · B | About | Display version, mode, environment and service hosts. |

**Data.** https://api.tvmaze.com supplies Show(id, name, genres[], network?.name, summary?). Mockoon at http://10.0.2.2:3001 stores Screening(id, showId, showName, day, question, countryCode?, countryName?). https://restcountries.conventus.de supplies Country(cca3, name.common, region, capital[]). The first capital is optional.

**Device.** Secure storage holds the session token. Preferences hold theme and camera portrait path. Timestamped JSON files cache countries and the latest series search.

**Split.** [TEAM.md](TEAM.md) records Aslan for A (catalogue and destination demo) and B (programme, profile and release demo). Pair evidence is pending.

**Risks.** If TVmaze fails offline, show the last cached search. If Mockoon stops, report the error and retry after restart. Use deterministic fakes for a disconnected demonstration.

**Scope record.** The original series programme gained optional country itineraries in 1.2. Discovery is the starting screen in 1.3. No dated instructor approval or scope-change agreement was found.
