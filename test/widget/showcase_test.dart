import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:introduceme/introduceme.dart';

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
}
