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
  bool _notifications = true;
  final GlobalKey _builderHintKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: exampleThemeMode,
      builder: (context, themeMode, _) {
        final scope = IntroduceMeScope.getNamed('main');
        final rendered = scope?.isTargetRendered('settings-toggle') ?? false;

        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: Icon(
                    rendered
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: rendered ? Colors.green : null,
                  ),
                  title: const Text('isTargetRendered'),
                  subtitle: Text("settings-toggle mounted: $rendered"),
                ),
              ),
              const SizedBox(height: 12),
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
                child: SwitchListTile(
                  title: const Text('Enable notifications'),
                  subtitle: const Text('Showcase on a different route'),
                  value: _notifications,
                  onChanged: (v) => setState(() => _notifications = v),
                ),
              ),
              const Divider(height: 32),
              _sectionTitle(context, 'Theme & storage'),
              ListTile(
                leading: const Icon(Icons.brightness_6),
                title: const Text('Theme mode'),
                subtitle: Text(_themeModeLabel(themeMode)),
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
              const ListTile(
                leading: Icon(Icons.save_outlined),
                title: Text('Persistence'),
                subtitle: Text(
                  'Example uses MemoryTourStorage. Production: SharedPrefsTourStorage.',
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
                    subtitle: const Text('Manual Showcase + GlobalKey'),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                title: const Text('Start builder demo tour'),
                subtitle: const Text(
                  'tour("builder-demo").step(…).start(context)',
                ),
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
                      .start(context);
                },
              ),
              const Divider(height: 32),
              _sectionTitle(context, 'Onboarding controls'),
              ListTile(
                title: const Text('Replay onboarding tour'),
                subtitle: const Text(
                  'resetTour + start(force, skipPersistenceCheck)',
                ),
                leading: const Icon(Icons.replay),
                onTap: () async {
                  await exampleTourStorage.resetTour('onboarding');
                  final named = IntroduceMeScope.getNamed('main');
                  if (named != null && context.mounted) {
                    await named.start(
                      'onboarding',
                      skipPersistenceCheck: true,
                      force: true,
                    );
                    if (context.mounted) Navigator.pop(context);
                  }
                },
              ),
              ListTile(
                title: const Text('Dismiss tour'),
                leading: const Icon(Icons.close),
                onTap: () => IntroduceMeScope.getNamed('main')?.dismiss(),
              ),
              const SizedBox(height: 16),
              Text(
                'Named scope: IntroduceMeScope.getNamed("main") works without '
                'BuildContext — used for replay above.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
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

  String _themeModeLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'Light — IntroduceMeTheme without glass',
      ThemeMode.dark => 'Dark — glass tooltip on FAB (enableGlassEffect)',
      ThemeMode.system => 'Follows system brightness',
    };
  }
}
