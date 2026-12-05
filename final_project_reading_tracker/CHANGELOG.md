# Changelog

All notable changes to this project are documented here. Format: [Keep a Changelog](https://keepachangelog.com).

## [1.1.0] — build 3 (exam session)

### Added
- Weekly goal feature: pages-per-week goal in shared_preferences, reading sessions on `/api/v1/sessions`, progress bar, two-column layout from 600 px.
- Book detail shows "On your shelf: N/M pages" (join of catalogue item and shelf entry by `bookKey`).
- Infinite scroll with the Open Library `page` parameter and a "Load more" fallback.
- Stale banner shows the cache age ("saved 2 h ago").
- Onboarding screen on first launch.
- Demo switch (USE_FAKES only) to make every fake fail with a chosen `ApiException`.

### Changed
- A 401 from the shelf backend signs the user out and returns to login.
- Version bumped to 1.1.0+3.

## [1.0.0] — build 1 (week 15 milestone)

### Added
- Login with a fake KBTU auth; token in secure storage; auth gate.
- Books catalogue from Open Library with debounced search and a file cache.
- My shelf: full CRUD against MockAPI.io (`/api/v1/shelf`), form with validators, date picker and PopScope.
- Settings (dark mode, default shelf filter, profile photo with camera permission flow, sign out) and About.
- Signed release configuration, icon and splash.
