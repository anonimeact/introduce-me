## 1.0.0

* Initial release.
* Showcase widgets: `Showcase`, `Showcase.auto`, `Showcase.withWidget`, `.introduceMe()`.
* Smart tour engine with auto-discovery (`id` + `order` + `tourId`), cross-screen resume, and named scopes.
* Tooltip placement (`auto` / `above` / `below` / `left` / `right`), arrows, and configurable actions.
* Multi-showcase via `groupId` + `isPrimary` (soft cap 8 targets).
* Overlay blur (`blurValue`), glass tooltip, floating action widget, and scroll loading widget.
* Persistence (`TourStorage`, `SharedPrefsTourStorage`, `MemoryTourStorage`) and analytics hooks.
* Lean rendering: single `OverlayPortal`, throttled/coalesced position tracking, performance-safe defaults.
