import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:introduceme/introduceme.dart';

Widget _scopedNavigator({
  required String scopeName,
  required RouteFactory onGenerateRoute,
  String initialRoute = '/',
}) {
  return IntroduceMeScopeWidget(
    scopeName: scopeName,
    storage: MemoryTourStorage(),
    routeSettleDelay: Duration.zero,
    child: Builder(
      builder: (context) => Navigator(
        observers: [IntroduceMeScope.of(context).navigatorObserver],
        initialRoute: initialRoute,
        onGenerateRoute: onGenerateRoute,
      ),
    ),
  );
}

void main() {
  group('IntroduceMeScope', () {
    testWidgets('registers and starts auto-discovery tour', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: IntroduceMeScopeWidget(
            storage: MemoryTourStorage(),
            child: Builder(
              builder: (context) {
                return Scaffold(
                  body: Column(
                    children: [
                      Showcase.auto(
                        id: 'step-1',
                        tourId: 'test-tour',
                        order: 1,
                        title: 'Hello',
                        description: 'World',
                        child: const Text('Target 1'),
                      ),
                      Showcase.auto(
                        id: 'step-2',
                        tourId: 'test-tour',
                        order: 2,
                        title: 'Second',
                        description: 'Step',
                        child: const Text('Target 2'),
                      ),
                      ElevatedButton(
                        onPressed: () =>
                            IntroduceMeScope.of(context).start('test-tour'),
                        child: const Text('Start'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.tap(find.text('Start'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Hello'), findsOneWidget);
      expect(find.text('World'), findsOneWidget);
    });

    testWidgets('skip abandons tour without marking it completed',
        (tester) async {
      final storage = MemoryTourStorage();
      var tourFinished = false;
      var tourAbandoned = false;

      await tester.pumpWidget(
        MaterialApp(
          home: IntroduceMeScopeWidget(
            storage: storage,
            analytics: TourAnalytics(
              onTourAbandoned: (_, __, ___) => tourAbandoned = true,
              onTourFinished: (_, __) => tourFinished = true,
            ),
            onFinish: () => tourFinished = true,
            child: Builder(
              builder: (context) {
                return Scaffold(
                  body: Column(
                    children: [
                      Showcase.auto(
                        id: 'step-1',
                        tourId: 'test-tour',
                        order: 1,
                        title: 'Hello',
                        description: 'World',
                        child: const Text('Target 1'),
                      ),
                      Showcase.auto(
                        id: 'step-2',
                        tourId: 'test-tour',
                        order: 2,
                        title: 'Second',
                        description: 'Step',
                        child: const Text('Target 2'),
                      ),
                      ElevatedButton(
                        onPressed: () =>
                            IntroduceMeScope.of(context).start('test-tour'),
                        child: const Text('Start'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.tap(find.text('Start'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Hello'), findsOneWidget);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('Hello'), findsNothing);
      expect(find.text('Second'), findsNothing);
      expect(tourAbandoned, isTrue);
      expect(tourFinished, isFalse);
      expect(await storage.isTourCompleted('test-tour'), isFalse);
    });

    testWidgets('named scope is accessible without context', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: IntroduceMeScopeWidget(
            scopeName: 'named',
            child: SizedBox(),
          ),
        ),
      );

      expect(IntroduceMeScope.getNamed('named'), isNotNull);
    });

    testWidgets('global enable/disable works', (tester) async {
      late IntroduceMeScopeHandle handle;

      await tester.pumpWidget(
        MaterialApp(
          home: IntroduceMeScopeWidget(
            enableShowcase: true,
            child: Builder(
              builder: (context) {
                handle = IntroduceMeScope.of(context);
                return Showcase.auto(
                  id: 'a',
                  tourId: 't',
                  order: 1,
                  title: 'T',
                  description: 'D',
                  child: const Text('X'),
                );
              },
            ),
          ),
        ),
      );

      await tester.pump();
      handle.setEnabled(false);
      await tester.pump();
      expect(handle.controller.enabled, isFalse);
    });
  });

  group('TourRegistry', () {
    test('sorts steps by order', () {
      final registry = TourRegistry();
      final link1 = LayerLink();
      final link2 = LayerLink();

      registry.register(
        ShowcaseRegistration(
          config: const ShowcaseStepConfig(id: 'b', tourId: 't', order: 2),
          layerLink: link2,
          targetKey: GlobalKey(),
        ),
      );
      registry.register(
        ShowcaseRegistration(
          config: const ShowcaseStepConfig(id: 'a', tourId: 't', order: 1),
          layerLink: link1,
          targetKey: GlobalKey(),
        ),
      );

      final steps = registry.registrationsForTour('t');
      expect(steps[0].config.id, 'a');
      expect(steps[1].config.id, 'b');
    });
  });

  group('MemoryTourStorage', () {
    test('persists tour completion state', () async {
      final storage = MemoryTourStorage();
      expect(await storage.isTourCompleted('onboarding'), isFalse);
      await storage.markTourCompleted('onboarding');
      expect(await storage.isTourCompleted('onboarding'), isTrue);
      await storage.resetTour('onboarding');
      expect(await storage.isTourCompleted('onboarding'), isFalse);
    });
  });

  group('IntroduceMeExtension', () {
    testWidgets('introduceMe wraps widget', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: IntroduceMeScopeWidget(
            child: const Text('Hello').introduceMe(
              id: 'x',
              tourId: 't',
              order: 1,
              title: 'Hi',
              auto: true,
            ),
          ),
        ),
      );

      expect(find.text('Hello'), findsOneWidget);
    });
  });

  group('TourBuilder', () {
    testWidgets('start resolves named scope and GlobalKey target',
        (tester) async {
      final key = GlobalKey();

      await tester.pumpWidget(
        MaterialApp(
          home: IntroduceMeScopeWidget(
            scopeName: 'main',
            storage: MemoryTourStorage(),
            child: Scaffold(
              body: Column(
                children: [
                  Showcase(
                    showcaseKey: key,
                    id: 'builder-hint',
                    tourId: 'builder-demo',
                    order: 0,
                    title: 'TourBuilder',
                    description: 'Fluent API',
                    child: const Text('Builder target'),
                  ),
                  Builder(
                    builder: (context) {
                      return ElevatedButton(
                        onPressed: () async {
                          await tour('builder-demo')
                              .step(
                                key: key,
                                id: 'builder-hint',
                                order: 0,
                                title: 'TourBuilder',
                                description: 'Fluent API',
                              )
                              .start(context, scopeName: 'main');
                        },
                        child: const Text('Start builder'),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start builder'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('TourBuilder'), findsWidgets);
      expect(IntroduceMeScope.getNamed('main')!.isActive, isTrue);
    });

    testWidgets('overlay visible on a pushed route', (tester) async {
      final key = GlobalKey();

      await tester.pumpWidget(
        MaterialApp(
          home: _scopedNavigator(
            scopeName: 'main',
            onGenerateRoute: (settings) {
              if (settings.name == '/pushed') {
                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (pushedContext) => Scaffold(
                    body: Column(
                      children: [
                        Showcase(
                          showcaseKey: key,
                          id: 'builder-hint',
                          tourId: 'builder-demo',
                          order: 0,
                          title: 'Pushed route tour',
                          description: 'Visible above this route.',
                          child: const Text('Builder target'),
                        ),
                        TextButton(
                          onPressed: () async {
                            await tour('builder-demo')
                                .step(
                                  key: key,
                                  id: 'builder-hint',
                                  order: 0,
                                  title: 'Pushed route tour',
                                  description: 'Visible above this route.',
                                )
                                .start(pushedContext, scopeName: 'main');
                          },
                          child: const Text('Start on pushed route'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return MaterialPageRoute<void>(
                settings: settings,
                builder: (context) => Scaffold(
                  body: TextButton(
                    onPressed: () {
                      Navigator.of(context).pushNamed('/pushed');
                    },
                    child: const Text('Open pushed route'),
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open pushed route'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start on pushed route'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Pushed route tour'), findsWidgets);
      expect(IntroduceMeScope.getNamed('main')!.isActive, isTrue);
    });
  });

  group('Cross-screen scroll safety', () {
    testWidgets(
      'onTargetClick navigates to cross-screen step on first tour run',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: _scopedNavigator(
              scopeName: 'cross-tap',
              onGenerateRoute: (settings) {
                if (settings.name == '/settings') {
                  return MaterialPageRoute<void>(
                    settings: settings,
                    builder: (_) => Scaffold(
                      body: Showcase.auto(
                        id: 'settings-item',
                        tourId: 'cross',
                        order: 1,
                        title: 'Settings step',
                        description: 'On another route',
                        child: const Text('SettingsStep'),
                      ),
                    ),
                  );
                }

                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (context) => Scaffold(
                    body: Showcase.auto(
                      id: 'home-item',
                      tourId: 'cross',
                      order: 0,
                      title: 'Home step',
                      description: 'Tap to open settings',
                      onTargetClick: () =>
                          Navigator.pushNamed(context, '/settings'),
                      child: const Text('OpenSettings'),
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final handle = IntroduceMeScope.getNamed('cross-tap')!;
        await handle.start('cross');
        await tester.pumpAndSettle();

        expect(
            handle.controller.steps.map((s) => s.effectiveId), ['home-item']);

        await handle.controller.handleTargetTap();
        for (var i = 0; i < 100; i++) {
          await tester.pump(const Duration(milliseconds: 20));
          if (handle.controller.activeRegistration?.effectiveId ==
              'settings-item') {
            break;
          }
        }

        expect(find.text('SettingsStep'), findsOneWidget);
        expect(
          handle.controller.activeRegistration?.effectiveId,
          'settings-item',
        );
      },
    );

    testWidgets(
      'onTargetClick does not skip a gap to a later mounted home step',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: _scopedNavigator(
              scopeName: 'cross-gap',
              onGenerateRoute: (settings) {
                if (settings.name == '/settings') {
                  return MaterialPageRoute<void>(
                    settings: settings,
                    builder: (_) => Scaffold(
                      body: Showcase.auto(
                        id: 'settings-toggle',
                        tourId: 'cross',
                        order: 5,
                        title: 'Cross-screen step',
                        description: 'On Settings route',
                        child: const Text('SettingsStep'),
                      ),
                    ),
                  );
                }

                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (context) => Scaffold(
                    body: Column(
                      children: [
                        Showcase.auto(
                          id: 'settings-action',
                          tourId: 'cross',
                          order: 4,
                          title: 'Settings',
                          description: 'Opens Settings',
                          onTargetClick: () =>
                              Navigator.pushNamed(context, '/settings'),
                          child: const Text('OpenSettings'),
                        ),
                        Showcase.auto(
                          id: 'home-far',
                          tourId: 'cross',
                          order: 7,
                          title: 'Later home step',
                          description: 'Must not show before Settings step',
                          child: const Text('HomeFar'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final handle = IntroduceMeScope.getNamed('cross-gap')!;
        await handle.start('cross', keys: [
          handle.registry.findById('settings-action')!.targetKey,
        ]);
        await tester.pumpAndSettle();

        expect(
          handle.controller.activeRegistration?.effectiveId,
          'settings-action',
        );

        await handle.controller.handleTargetTap();
        for (var i = 0; i < 100; i++) {
          await tester.pump(const Duration(milliseconds: 20));
          if (handle.controller.activeRegistration?.effectiveId ==
              'settings-toggle') {
            break;
          }
        }

        expect(find.text('SettingsStep'), findsOneWidget);
        expect(
          handle.controller.activeRegistration?.effectiveId,
          'settings-toggle',
        );
        expect(find.text('Later home step'), findsNothing);
      },
    );

    testWidgets(
      'does not scroll a backgrounded route while waiting for a target on '
      'another route',
      (tester) async {
        final homeScrollController = ScrollController();

        await tester.pumpWidget(
          MaterialApp(
            home: _scopedNavigator(
              scopeName: 'cross-screen',
              onGenerateRoute: (settings) {
                if (settings.name == '/settings') {
                  return MaterialPageRoute<void>(
                    settings: settings,
                    builder: (_) => Scaffold(
                      body: Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 40),
                          child: Showcase.auto(
                            id: 'settings-item',
                            tourId: 'cross',
                            order: 1,
                            title: 'Settings step',
                            description: 'On another route',
                            child: const Text('SettingsStep'),
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (context) => Scaffold(
                    // Mirrors the real example: the actionable target
                    // (like `nav-home`/`settings-action`) sits outside the
                    // scrollable body, so it presents instantly without
                    // needing to scroll.
                    body: Column(
                      children: [
                        Showcase.auto(
                          id: 'home-item',
                          tourId: 'cross',
                          order: 0,
                          title: 'Home step',
                          description: 'On Home',
                          onTargetClick: () =>
                              Navigator.pushNamed(context, '/settings'),
                          child: const Text('HomeStep'),
                        ),
                        Expanded(
                          child: ListView(
                            controller: homeScrollController,
                            children: [
                              // Registered under the same tour so it is a
                              // candidate the buggy scrollable-lookup used
                              // to pick — same as `arrow-demo` (order 0)
                              // in the real Home screen's list.
                              Showcase.auto(
                                id: 'home-list-item',
                                tourId: 'cross',
                                order: 99,
                                title: 'List item',
                                description: 'Inside the scrollable list',
                                child: const Text('HomeListItem'),
                              ),
                              ...List.generate(
                                40,
                                (i) => SizedBox(
                                  height: 60,
                                  child: Text('Item $i'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final handle = IntroduceMeScope.getNamed('cross-screen')!;
        await handle.start('cross');
        await tester.pumpAndSettle();

        expect(find.text('HomeStep'), findsOneWidget);
        expect(homeScrollController.offset, 0);

        Navigator.of(tester.element(find.text('HomeStep'))).pushNamed(
          '/settings',
        );
        await tester.pumpAndSettle();
        await handle.next();
        for (var i = 0; i < 100; i++) {
          await tester.pump(const Duration(milliseconds: 20));
          if (handle.controller.activeRegistration?.effectiveId ==
              'settings-item') {
            break;
          }
        }

        expect(find.text('SettingsStep'), findsOneWidget);
        expect(
          homeScrollController.offset,
          0,
          reason: "Home's ListView must stay put while backgrounded — it "
              'should never be nudged while looking for a target that '
              'lives on the Settings route.',
        );

        Navigator.of(tester.element(find.text('SettingsStep'))).pop();
        await tester.pumpAndSettle();

        expect(homeScrollController.offset, 0);
      },
    );

    testWidgets(
      'returns to the previous route and presents the next home step',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: _scopedNavigator(
              scopeName: 'cross-return',
              onGenerateRoute: (settings) {
                if (settings.name == '/settings') {
                  return MaterialPageRoute<void>(
                    settings: settings,
                    builder: (_) => Scaffold(
                      body: Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 40),
                          child: Showcase.auto(
                            id: 'settings-item',
                            tourId: 'cross',
                            order: 1,
                            title: 'Settings step',
                            description: 'On another route',
                            child: const Text('SettingsStep'),
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (context) => Scaffold(
                    body: Column(
                      children: [
                        Showcase.auto(
                          id: 'home-item',
                          tourId: 'cross',
                          order: 0,
                          title: 'Home step',
                          description: 'On Home',
                          onTargetClick: () =>
                              Navigator.pushNamed(context, '/settings'),
                          child: const Text('HomeStep'),
                        ),
                        Showcase.auto(
                          id: 'home-next',
                          tourId: 'cross',
                          order: 2,
                          title: 'Next home step',
                          description: 'After returning from Settings',
                          child: const Text('HomeNext'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final handle = IntroduceMeScope.getNamed('cross-return')!;
        await handle.start('cross');
        await tester.pumpAndSettle();

        Navigator.of(tester.element(find.text('HomeStep'))).pushNamed(
          '/settings',
        );
        await tester.pumpAndSettle();
        final nextFuture = handle.next();
        for (var i = 0; i < 100; i++) {
          await tester.pump(const Duration(milliseconds: 20));
          if (handle.controller.activeRegistration?.effectiveId ==
              'settings-item') {
            break;
          }
        }
        await nextFuture;
        expect(find.text('SettingsStep'), findsOneWidget);

        final returnFuture = handle.next();
        for (var i = 0; i < 150; i++) {
          await tester.pump(const Duration(milliseconds: 20));
          if (handle.controller.activeRegistration?.effectiveId ==
              'home-next') {
            break;
          }
        }
        await returnFuture;
        // A few more frames so the overlay's post-frame listeners settle:
        // OverlayHost syncs the new registration, then PositionTracker
        // measures its rect and triggers one more rebuild for the tooltip.
        for (var i = 0; i < 5; i++) {
          await tester.pump();
        }

        expect(find.text('SettingsStep'), findsNothing);
        expect(find.text('HomeNext'), findsOneWidget);
        expect(find.text('Next home step'), findsOneWidget);
        expect(handle.controller.activeRegistration?.effectiveId, 'home-next');
      },
    );
  });
}
