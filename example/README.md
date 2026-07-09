# Introduce Me — Example App

Runnable demo for every major feature in the `introduceme` package.

## Run

```bash
cd example
flutter pub get
flutter run
```

The onboarding tour (`onboarding`) starts automatically on launch.

## What this demo covers

| Category | Features |
|----------|----------|
| **Wrappers** | `IntroduceMeScopeWidget`, `Showcase.auto`, `Showcase`, `Showcase.withWidget`, `.introduceMe()` |
| **Tour engine** | Auto-discovery, 16 ordered steps, tab sync, cross-screen resume |
| **Tooltip** | Arrow, 4 placements, `tooltipActions` + `TooltipActionConfig`, styling, glass effect |
| **Overlay** | `blurValue`, `overlayOpacity`, `disableBarrierInteraction`, floating skip, scroll loading |
| **Multi** | `groupId` + `isPrimary` (2 targets, 1 tooltip) |
| **Gestures** | Tap, double-tap, long-press, tooltip tap, barrier click, rect updates, `disposeOnTap` |
| **Animation** | Opt-in scale & moving, `autoPlayDelay` |
| **Persistence** | `MemoryTourStorage` + replay from Settings (`SharedPrefsTourStorage` noted) |
| **Analytics** | All `TourAnalytics` hooks (see debug console) |
| **Scopes** | Named scope `main` for replay without context |
| **Builder** | `TourBuilder` / `tour()` mini demo on Settings |
| **Theme** | `IntroduceMeTheme` light/dark toggle in Settings |

See the main [README](../README.md#example-app) for the full step-by-step tour table.

## Screens

- **Home** — tooltip variants, multi-showcase, blur, dismiss-on-tap, gestures, lazy list scroll
- **Profile** — manual `Showcase` + gradient `Showcase.withWidget`
- **Settings** — cross-screen step, `isTargetRendered`, theme mode, `TourBuilder`, replay / dismiss

## Tips

- Use **Skip tour** (bottom overlay) or **Skip tour** on step 0 to abandon.
- Open **Settings** during the tour to see cross-route continuation.
- Step **dismiss-demo** (`disposeOnTap`) ends the tour when you tap the card — use **Replay** in Settings.
- Step **animations-demo** auto-advances after 3 seconds (`autoPlayDelay`).
- Watch the debug console for analytics and gesture callback logs.
