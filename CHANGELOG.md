## 1.1.0

* **Accessibility:** `enableSemantics` on scope and per step (default `true`) — screen-reader labels on overlay hit areas and default tooltips.
* **Resilience:** `skipIfTargetNotPresent` + `missingTargetTimeout` — auto-skip steps whose target never becomes visible; fires `TourAnalytics.onStepSkipped`.
* **Auto-scroll toggle:** `enableAutoScroll` on scope and per step (default `true`). When `false`, the tour waits for manual scroll; `scrollAlignment` only applies when auto-scroll runs.
* **Dismiss reasons:** `onDismiss(tourId, TourDismissReason)` on scope — `skipped`, `barrierTap`, `disabledScope`, `programmatic` (not fired on normal tour completion).
* **Tooltip actions:** per-button `backgroundColor`, `textColor`, `textStyle`, `borderRadius`, `padding`, `hideWhen` predicate, and `TooltipActionPosition` (`inside` / `outside`).
* **Look presets:** `ShowcaseLook` (`material`, `ios`, `glass`, `neumorphism`, `retro`, `neoBrutalism`) via `IntroduceMeTheme.look` and per-step `look` — styles tooltip, buttons, and target highlight ring (not barrier/blur).
* Example app: new demo steps, Settings look dropdown, resilience tour, `onDismiss` SnackBar.
* Tests: widget tests for all new features in `test/features_priority_test.dart`.

## 1.0.0

* Initial release.
* Showcase widgets: `Showcase`, `Showcase.auto`, `Showcase.withWidget`, `.introduceMe()`.
* Smart tour engine with auto-discovery (`id` + `order` + `tourId`), cross-screen resume, and named scopes.
* Cross-screen: defer advance after `onTargetClick` when the next step is on an unmounted route; order-gap detection so later mounted steps are not skipped; `routeSettleDelay` for stable tooltip positioning after route transitions; the outgoing tooltip is hidden immediately while waiting instead of lingering over the new route.
* Fix: the overlay could silently miss updates right after a route push/pop finished animating (its rebuild was only deferred to "the next frame", which may never arrive if nothing else requests one) — the tooltip now reliably reappears for the next cross-screen step.
* Tooltip placement (`auto` / `above` / `below` / `left` / `right`), arrows, and configurable actions.
* Multi-showcase via `groupId` + `isPrimary` (soft cap 8 targets).
* Overlay blur (`blurValue`), glass tooltip, floating action widget, and scroll loading widget.
* Persistence (`TourStorage`, `SharedPrefsTourStorage`, `MemoryTourStorage`) and analytics hooks.
* Lean rendering: single `OverlayPortal`, throttled/coalesced position tracking, performance-safe defaults.
