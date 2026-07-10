import 'package:flutter/material.dart';
import 'package:introduceme/introduceme.dart';

import '../example_app_state.dart';
import '../example_storage.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final GlobalKey _builderHintKey = GlobalKey();
  final GlobalKey _branchStartKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  bool _showConditionalWidget = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _startBranchingDemo() async {
    final scope = IntroduceMeScope.getNamed('main');
    if (scope == null) return;

    await scope.dismiss();
    // Resilience demo sets this on the shared controller — reset so
    // branching targets are not silently auto-skipped.
    scope.controller.skipIfTargetNotPresent = false;

    final branchContext = _branchStartKey.currentContext;
    if (branchContext != null && branchContext.mounted) {
      await Scrollable.ensureVisible(
        branchContext,
        alignment: 0.05,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
      await WidgetsBinding.instance.endOfFrame;
    }

    await scope.start(
      'branching-demo',
      skipPersistenceCheck: true,
      force: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: exampleThemeMode,
      builder: (context, themeMode, _) {
        final scope = IntroduceMeScope.getNamed('main');

        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            children: [
              _sectionTitle(context, 'Theme'),
              ListTile(
                leading: const Icon(Icons.brightness_6),
                title: const Text('Theme mode'),
                trailing: DropdownButton<ThemeMode>(
                  value: themeMode,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text('System'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.light,
                      child: Text('Light'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.dark,
                      child: Text('Dark'),
                    ),
                  ],
                  onChanged: (mode) {
                    if (mode != null) exampleThemeMode.value = mode;
                  },
                ),
              ),
              const Divider(height: 32),
              _sectionTitle(context, 'TourBuilder'),
              Showcase(
                showcaseKey: _builderHintKey,
                id: 'builder-hint',
                tourId: 'builder-demo',
                order: 0,
                title: 'TourBuilder target',
                description: 'Started via tour().step(key: …).start(context).',
                showArrow: true,
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.build_outlined),
                    title: const Text('Builder hint target'),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                title: const Text('Start builder demo tour'),
                leading: const Icon(Icons.play_arrow),
                onTap: () async {
                  scope?.dismiss();
                  await tour('builder-demo')
                      .step(
                        key: _builderHintKey,
                        id: 'builder-hint',
                        order: 0,
                        title: 'TourBuilder',
                        description: 'Fluent API with GlobalKey targets.',
                      )
                      .persist(storage: exampleTourStorage)
                      .start(context, scopeName: 'main');
                },
              ),
              const Divider(height: 32),
              _sectionTitle(context, 'Look'),
              ValueListenableBuilder<ShowcaseLook?>(
                valueListenable: exampleLook,
                builder: (context, selectedLook, _) {
                  return ListTile(
                    leading: const Icon(Icons.format_paint_outlined),
                    title: const Text('Global look preset'),
                    trailing: DropdownButton<ShowcaseLook?>(
                      value: selectedLook,
                      underline: const SizedBox.shrink(),
                      items: [
                        const DropdownMenuItem<ShowcaseLook?>(
                          value: null,
                          child: Text('Default (none)'),
                        ),
                        ...ShowcaseLook.values.map(
                          (look) => DropdownMenuItem(
                            value: look,
                            child: Text(look.name),
                          ),
                        ),
                      ],
                      onChanged: (look) => exampleLook.value = look,
                    ),
                  );
                },
              ),
              const Divider(height: 32),
              _sectionTitle(context, 'Resilience demo'),
              Showcase.auto(
                id: 'resilience-start',
                tourId: 'resilience-demo',
                order: 0,
                title: 'Resilience start',
                description: 'First step of skipIfTargetNotPresent demo.',
                child: const ListTile(
                  leading: Icon(Icons.play_circle_outline),
                  title: Text('Resilience tour anchor'),
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.visibility_outlined),
                title: const Text('Show conditional target'),
                subtitle: const Text(
                  'Off by default — middle step is skipped automatically',
                ),
                value: _showConditionalWidget,
                onChanged: (v) => setState(() => _showConditionalWidget = v),
              ),
              Showcase.auto(
                id: 'conditional-target',
                tourId: 'resilience-demo',
                order: 1,
                title: 'Conditional target',
                description:
                    'skipIfTargetNotPresent: true — skipped when hidden below.',
                skipIfTargetNotPresent: true,
                enableAutoScroll: false,
                child: _showConditionalWidget
                    ? const ListTile(
                        leading: Icon(Icons.check_circle_outline),
                        title: Text('Conditional showcase'),
                      )
                    : const SizedBox.shrink(),
              ),
              Showcase.auto(
                id: 'resilience-final',
                tourId: 'resilience-demo',
                order: 2,
                title: 'Resilience final',
                description: 'Reached after optional middle step.',
                child: const ListTile(
                  leading: Icon(Icons.flag_outlined),
                  title: Text('Final resilience step'),
                ),
              ),
              ListTile(
                title: const Text('Start resilience demo tour'),
                leading: const Icon(Icons.shield_outlined),
                onTap: () {
                  scope?.dismiss();
                  scope?.controller.skipIfTargetNotPresent = true;
                  scope?.start(
                    'resilience-demo',
                    skipPersistenceCheck: true,
                    force: true,
                  );
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.power_settings_new),
                title: const Text('Disable showcase scope'),
                subtitle: const Text(
                  'setEnabled(false) while a tour runs → disabledScope dismiss',
                ),
                value: scope?.controller.enabled ?? true,
                onChanged: (enabled) => scope?.setEnabled(enabled),
              ),
              const Divider(height: 32),
              _sectionTitle(context, 'Onboarding controls'),
              Showcase.auto(
                id: 'settings-toggle',
                tourId: 'onboarding',
                order: 5,
                title: 'Cross-screen step',
                description:
                    'This target lives on a pushed route. The tour waits, then '
                    'resumes when Settings mounts.',
                showArrow: true,
                tooltipPlacement: TooltipPlacement.below,
                child: ListTile(
                  leading: const Icon(Icons.open_in_new),
                  title: const Text('Cross-screen target'),
                ),
              ),
              ListTile(
                title: const Text('Replay onboarding tour'),
                leading: const Icon(Icons.replay),
                onTap: () async {
                  await exampleTourStorage.resetTour('onboarding');
                  final named = IntroduceMeScope.getNamed('main');
                  if (named == null) return;
                  named.dismiss();
                  if (context.mounted && Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                  await Future.delayed(const Duration(milliseconds: 300));
                  prepareOnboardingReplay?.call();
                  await Future.delayed(const Duration(milliseconds: 100));
                  await named.start(
                    'onboarding',
                    skipPersistenceCheck: true,
                    force: true,
                  );
                },
              ),
              ListTile(
                title: const Text('Dismiss tour'),
                leading: const Icon(Icons.close),
                onTap: () => IntroduceMeScope.getNamed('main')?.dismiss(),
              ),
              const Divider(height: 32),
              // Kept below the cross-screen `settings-toggle` step (not
              // above it) — inserting more content earlier in this list
              // pushes `settings-toggle` further down, past the initial
              // viewport. `ListView`'s sliver then only builds nearby
              // children, so the target may not register in time for the
              // onboarding tour's cross-screen advance and gets skipped.
              _sectionTitle(context, 'Branching demo (onDetermineNextStep)'),
              KeyedSubtree(
                key: _branchStartKey,
                child: Showcase.auto(
                  id: 'branch-start',
                  tourId: 'branching-demo',
                  order: 0,
                  title: 'Branching start',
                  description:
                      'onDetermineNextStep picks Guest or Member below based '
                      'on the toggle — no manual step-skipping needed.',
                  child: const ListTile(
                    leading: Icon(Icons.call_split),
                    title: Text('Branch tour anchor'),
                  ),
                ),
              ),
              ListTile(
                title: const Text('Start branching demo tour'),
                leading: const Icon(Icons.call_split),
                onTap: _startBranchingDemo,
              ),
              ValueListenableBuilder<bool>(
                valueListenable: exampleUserIsMember,
                builder: (context, isMember, _) {
                  return SwitchListTile(
                    secondary: const Icon(Icons.badge_outlined),
                    title: const Text('Simulate logged-in member'),
                    subtitle: const Text(
                      'Toggle before starting — changes which branch runs',
                    ),
                    value: isMember,
                    onChanged: (v) => exampleUserIsMember.value = v,
                  );
                },
              ),
              Showcase.auto(
                id: 'branch-guest',
                tourId: 'branching-demo',
                order: 1,
                title: 'Guest path',
                description:
                    'Only reached when not a member — onDetermineNextStep '
                    'then jumps straight to "Branch finish", skipping '
                    'the Member step.',
                child: const ListTile(
                  leading: Icon(Icons.person_outline),
                  title: Text('Guest tip'),
                ),
              ),
              Showcase.auto(
                id: 'branch-member',
                tourId: 'branching-demo',
                order: 2,
                title: 'Member path',
                description:
                    'Only reached for members — onDetermineNextStep jumps '
                    'here instead of the Guest step.',
                child: const ListTile(
                  leading: Icon(Icons.workspace_premium_outlined),
                  title: Text('Member tip'),
                ),
              ),
              Showcase.auto(
                id: 'branch-final',
                tourId: 'branching-demo',
                order: 3,
                title: 'Branch finish',
                description: 'Both the Guest and Member paths converge here.',
                child: const ListTile(
                  leading: Icon(Icons.flag_outlined),
                  title: Text('Branch finish'),
                ),
              ),
              const Divider(height: 32),
              _notesSection(context),
            ],
          ),
        );
      },
    );
  }

  Widget _notesSection(BuildContext context) {
    final noteStyle = Theme.of(context).textTheme.bodySmall;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, 'Catatan'),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  Icons.open_in_new,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: const Text('Cross-screen target'),
                subtitle: Text(
                  'Onboarding step 5 — target di route yang di-push.',
                  style: noteStyle,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  Icons.brightness_6,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: const Text('Theme mode'),
                subtitle: Text(
                  'Light — IntroduceMeTheme tanpa glass. '
                  'Dark — glass tooltip di FAB (enableGlassEffect). '
                  'System — ikuti brightness perangkat.',
                  style: noteStyle,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  Icons.build_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: const Text('Builder hint target'),
                subtitle: Text(
                  'Manual Showcase + GlobalKey.',
                  style: noteStyle,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  Icons.save_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: const Text('Persistence'),
                subtitle: Text(
                  'Example memakai MemoryTourStorage. '
                  'Production: SharedPrefsTourStorage.',
                  style: noteStyle,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  Icons.hub_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: const Text('Named scope'),
                subtitle: Text(
                  'IntroduceMeScope.getNamed("main") bekerja tanpa '
                  'BuildContext — dipakai untuk replay di atas.',
                  style: noteStyle,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  Icons.code,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: const Text('TourBuilder'),
                subtitle: Text(
                  'tour("builder-demo").step(…).start(context)',
                  style: noteStyle,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  Icons.replay,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: const Text('Replay onboarding'),
                subtitle: Text(
                  'resetTour + start(force, skipPersistenceCheck)',
                  style: noteStyle,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
