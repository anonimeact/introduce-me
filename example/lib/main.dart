import 'package:flutter/material.dart';
import 'package:introduceme/introduceme.dart';

import 'example_app_state.dart';
import 'example_storage.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  runApp(const IntroduceMeExampleApp());
}

class IntroduceMeExampleApp extends StatelessWidget {
  const IntroduceMeExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: exampleThemeMode,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: 'Introduce Me Example',
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6C63FF),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
            extensions: const [
              IntroduceMeTheme(
                barrierColor: Color(0xB3000000),
                tooltipBackgroundColor: Color(0xFF1E1E2E),
                enableGlassEffect: false,
                blurValue: 0,
              ),
            ],
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6C63FF),
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
            extensions: const [
              IntroduceMeTheme(
                barrierColor: Color(0xCC000000),
                tooltipBackgroundColor: Color(0xFF2A2A3E),
                enableGlassEffect: true,
                glassBlurSigma: 16,
              ),
            ],
          ),
          home: IntroduceMeScopeWidget(
            scopeName: 'main',
            storage: exampleTourStorage,
            scrollLoadingWidget: const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Scrolling to target…'),
                ],
              ),
            ),
            floatingActionWidget: Builder(
              builder: (context) {
                return Material(
                  color: Theme.of(
                    context,
                  ).colorScheme.surface.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(24),
                  elevation: 4,
                  child: TextButton.icon(
                    onPressed: () => IntroduceMeScope.of(context).skip(),
                    icon: const Icon(Icons.skip_next),
                    label: const Text('Skip tour'),
                  ),
                );
              },
            ),
            analytics: TourAnalytics(
              onStepShown: (tourId, stepId, _) {
                debugPrint('📍 Step shown: $tourId/$stepId');
              },
              onStepSkipped: (tourId, stepId) {
                debugPrint('⏭️ Step skipped: $tourId/$stepId');
              },
              onStepCompleted: (tourId, stepId, duration) {
                debugPrint(
                  '✓ Step done: $tourId/$stepId (${duration.inMilliseconds}ms)',
                );
              },
              onTourAbandoned: (tourId, done, total) {
                debugPrint('⚠️ Abandoned: $tourId ($done/$total)');
              },
              onTourFinished: (tourId, duration) {
                debugPrint(
                  '✅ Tour finished: $tourId in ${duration.inMilliseconds}ms',
                );
              },
            ),
            onFinish: () => debugPrint('🎉 Onboarding complete!'),
            child: const MainShell(),
          ),
          routes: {
            '/profile': (_) => const ProfileScreen(),
            '/settings': (_) => const SettingsScreen(),
          },
        );
      },
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _profileStepIds = {'avatar', 'custom-tooltip'};
  static const _homeStepIds = {
    'arrow-demo',
    'featured-item',
    'multi-a',
    'side-tooltip',
    'styled-tooltip',
    'blur-overlay',
    'dismiss-demo',
    'gestures-demo',
    'animations-demo',
  };

  int _tabIndex = 0;
  TourController? _tourController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final scope = IntroduceMeScope.of(context);
      _tourController = scope.controller;
      _tourController!.addListener(_syncTabWithTour);
      scope.start('onboarding');
    });
  }

  @override
  void dispose() {
    _tourController?.removeListener(_syncTabWithTour);
    super.dispose();
  }

  void _syncTabWithTour() {
    if (!mounted) return;
    final stepId = _tourController?.activeConfig?.id;
    if (stepId == null) return;

    if (_profileStepIds.contains(stepId) && _tabIndex != 1) {
      setState(() => _tabIndex = 1);
    } else if (_homeStepIds.contains(stepId) && _tabIndex != 0) {
      setState(() => _tabIndex = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Introduce Me'),
        actions: [
          Showcase.auto(
            id: 'settings-action',
            tourId: 'onboarding',
            order: 4,
            title: 'Settings',
            description:
                'Opens Settings — next step is on another route (cross-screen).',
            showArrow: true,
            tooltipPlacement: TooltipPlacement.below,
            onTargetClick: () {
              Navigator.pushNamed(context, '/settings');
            },
            child: IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.pushNamed(context, '/settings'),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: const [HomeScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          NavigationDestination(
            icon: Showcase.auto(
              id: 'nav-home',
              tourId: 'onboarding',
              order: 1,
              title: 'Home',
              description: 'Auto-discovery on bottom navigation.',
              showArrow: true,
              child: const Icon(Icons.home_outlined),
            ),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Showcase.auto(
              id: 'nav-profile',
              tourId: 'onboarding',
              order: 3,
              title: 'Profile',
              description: 'Tab sync switches IndexedStack during the tour.',
              showArrow: true,
              child: const Icon(Icons.person_outline),
            ),
            label: 'Profile',
          ),
        ],
      ),
      floatingActionButton: Showcase.auto(
        id: 'fab-add',
        tourId: 'onboarding',
        order: 2,
        title: 'Quick Add',
        description:
            'Glass tooltip (enableGlassEffect) + TooltipPlacement.above.',
        targetShapeBorder: const CircleBorder(),
        enableGlassEffect: true,
        showArrow: true,
        tooltipPlacement: TooltipPlacement.above,
        targetTooltipGap: 8,
        overlayPadding: const EdgeInsets.all(2),
        child: FloatingActionButton(
          onPressed: () {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('FAB tapped!')));
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
