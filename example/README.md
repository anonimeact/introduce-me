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
| **Tour engine** | Auto-discovery, 22 ordered steps, tab sync, cross-screen resume (`navigatorObserver`, `onTargetClick`, `routeSettleDelay`) |
| **Tooltip** | Arrow, placements, `tooltipActions` + styling, `hideWhen`, `TooltipActionPosition.outside`, glass effect |
| **Overlay** | `blurValue`, `overlayOpacity`, `disableBarrierInteraction`, floating skip, scroll loading |
| **Multi** | `groupId` + `isPrimary` (2 targets, 1 tooltip) |
| **Gestures** | Tap, double-tap, long-press, tooltip tap, barrier click, rect updates, `disposeOnTap` |
| **Animation** | Opt-in scale & moving, `autoPlayDelay` |
| **Accessibility** | `enableSemantics: false` comparison step |
| **Resilience** | `skipIfTargetNotPresent` (`resilience-demo` tour in Settings) |
| **Auto-scroll** | Default scroll + `enableAutoScroll: false` manual-scroll step |
| **Dismiss** | `onDismiss` SnackBar (`skipped`, `barrierTap`, `disabledScope`) |
| **Look presets** | Settings global look dropdown + per-step `look-override` |
| **Persistence** | `MemoryTourStorage` + replay from Settings (`SharedPrefsTourStorage` noted) |
| **Analytics** | All `TourAnalytics` hooks (see debug console) |
| **Scopes** | Named scope `main` for replay without context |
| **Builder** | `TourBuilder` / `tour()` mini demo on Settings |
| **Theme** | `IntroduceMeTheme` light/dark toggle + `ShowcaseLook` in Settings |

See the main [README](../README.md#example-app) for the full step-by-step tour table. Cross-screen setup is documented in [Cross-screen tours](../README.md#cross-screen-tours).

## Screens

- **Home** — tooltip variants, multi-showcase, blur, dismiss-on-tap, gestures, lazy list scroll, styled actions, look override, semantics comparison, manual scroll
- **Profile** — manual `Showcase` + gradient `Showcase.withWidget`
- **Settings** — cross-screen step, look dropdown, resilience demo, `setEnabled` toggle, `TourBuilder`, replay / dismiss

## Tips

- Use **Skip tour** (bottom overlay) or **Skip tour** on step 0 to abandon — watch the `onDismiss` SnackBar.
- At step **4**, tap the **Settings** app-bar icon to see cross-screen navigation to step **5**.
- In **Settings**, pick a **Global look preset** and replay onboarding to see all steps in that style.
- Start **Resilience demo tour** with the conditional target switch off to see `skipIfTargetNotPresent`.
- Toggle **Disable showcase scope** during a tour to trigger `TourDismissReason.disabledScope`.
- If the tooltip is slightly offset after changing screens, adjust `routeSettleDelay` in `main.dart` (see package README).
- Step **dismiss-demo** (`disposeOnTap`) ends the tour when you tap the card — use **Replay** in Settings.
- Step **animations-demo** auto-advances after 3 seconds (`autoPlayDelay`).
- Watch the debug console for analytics and gesture callback logs.
