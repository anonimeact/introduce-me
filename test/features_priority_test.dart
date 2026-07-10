import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:introduceme/introduceme.dart';

Widget _tourScaffold({
  required Widget Function(BuildContext context) body,
  MemoryTourStorage? storage,
  void Function(String tourId, TourDismissReason reason)? onDismiss,
  bool skipIfTargetNotPresent = false,
  Duration missingTargetTimeout = const Duration(milliseconds: 48),
  bool enableAutoScroll = true,
  TourAnalytics? analytics,
  OnDetermineNextStep? onDetermineNextStep,
}) {
  return MaterialApp(
    home: IntroduceMeScopeWidget(
      storage: storage ?? MemoryTourStorage(),
      routeSettleDelay: Duration.zero,
      onDismiss: onDismiss,
      skipIfTargetNotPresent: skipIfTargetNotPresent,
      missingTargetTimeout: missingTargetTimeout,
      enableAutoScroll: enableAutoScroll,
      analytics: analytics,
      onDetermineNextStep: onDetermineNextStep,
      child: Builder(
        builder: (context) {
          return Scaffold(
            body: body(context),
          );
        },
      ),
    ),
  );
}

void main() {
  group('enableSemantics', () {
    testWidgets('exposes semantics label when enabled', (tester) async {
      late BuildContext scopeContext;

      await tester.pumpWidget(
        _tourScaffold(
          body: (context) {
            scopeContext = context;
            return Column(
              children: [
                Showcase.auto(
                  id: 'sem',
                  tourId: 't',
                  order: 1,
                  title: 'Hello',
                  description: 'World',
                  enableSemantics: true,
                  child: const Text('Target'),
                ),
                ElevatedButton(
                  onPressed: () => IntroduceMeScope.of(context).start('t'),
                  child: const Text('Start'),
                ),
              ],
            );
          },
        ),
      );

      await tester.tap(find.text('Start'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Hello. World'), findsWidgets);
      expect(
        IntroduceMeScope.of(scopeContext).controller.enableSemantics,
        isTrue,
      );
    });

    testWidgets('omits semantics wrapper when disabled', (tester) async {
      await tester.pumpWidget(
        _tourScaffold(
          body: (context) {
            return Column(
              children: [
                Showcase.auto(
                  id: 'sem',
                  tourId: 't',
                  order: 1,
                  title: 'Hello',
                  description: 'World',
                  enableSemantics: false,
                  child: const Text('Target'),
                ),
                ElevatedButton(
                  onPressed: () => IntroduceMeScope.of(context).start('t'),
                  child: const Text('Start'),
                ),
              ],
            );
          },
        ),
      );

      await tester.tap(find.text('Start'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Hello. World'), findsNothing);
    });
  });

  group('onDismiss reason', () {
    testWidgets('skip reports TourDismissReason.skipped', (tester) async {
      TourDismissReason? reason;
      late IntroduceMeScopeHandle handle;

      await tester.pumpWidget(
        _tourScaffold(
          onDismiss: (_, r) => reason = r,
          body: (context) {
            handle = IntroduceMeScope.of(context);
            return Column(
              children: [
                Showcase.auto(
                  id: 'a',
                  tourId: 't',
                  order: 1,
                  title: 'T',
                  child: const Text('Target'),
                ),
                ElevatedButton(
                  onPressed: () => handle.start('t'),
                  child: const Text('Start'),
                ),
              ],
            );
          },
        ),
      );

      await tester.tap(find.text('Start'));
      await tester.pump();
      await tester.pumpAndSettle();
      await handle.skip();
      await tester.pump();

      expect(reason, TourDismissReason.skipped);
    });

    testWidgets('setEnabled(false) reports disabledScope', (tester) async {
      TourDismissReason? reason;
      late IntroduceMeScopeHandle handle;

      await tester.pumpWidget(
        _tourScaffold(
          onDismiss: (_, r) => reason = r,
          body: (context) {
            handle = IntroduceMeScope.of(context);
            return Column(
              children: [
                Showcase.auto(
                  id: 'a',
                  tourId: 't',
                  order: 1,
                  title: 'T',
                  child: const Text('Target'),
                ),
                ElevatedButton(
                  onPressed: () => handle.start('t'),
                  child: const Text('Start'),
                ),
              ],
            );
          },
        ),
      );

      await tester.tap(find.text('Start'));
      await tester.pump();
      await tester.pumpAndSettle();
      handle.setEnabled(false);
      await tester.pump();

      expect(reason, TourDismissReason.disabledScope);
    });

    testWidgets('completeTour does not call onDismiss', (tester) async {
      var dismissCount = 0;
      late IntroduceMeScopeHandle handle;

      await tester.pumpWidget(
        _tourScaffold(
          onDismiss: (_, __) => dismissCount++,
          body: (context) {
            handle = IntroduceMeScope.of(context);
            return Column(
              children: [
                Showcase.auto(
                  id: 'only',
                  tourId: 't',
                  order: 1,
                  title: 'Done',
                  tooltipActions: const [
                    TooltipActionButton(
                      label: 'Finish',
                      type: TooltipActionType.next,
                    ),
                  ],
                  child: const Text('Target'),
                ),
                ElevatedButton(
                  onPressed: () => handle.start('t'),
                  child: const Text('Start'),
                ),
              ],
            );
          },
        ),
      );

      await tester.tap(find.text('Start'));
      await tester.pump();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();

      expect(dismissCount, 0);
      expect(handle.controller.status, TourStatus.completed);
    });
  });

  group('skipIfTargetNotPresent', () {
    testWidgets('auto-skips off-screen step when enabled', (tester) async {
      String? skippedId;
      late IntroduceMeScopeHandle handle;

      await tester.binding.setSurfaceSize(const Size(400, 500));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _tourScaffold(
          skipIfTargetNotPresent: true,
          missingTargetTimeout: const Duration(milliseconds: 96),
          body: (context) {
            handle = IntroduceMeScope.of(context);
            return SingleChildScrollView(
              child: Column(
                children: [
                  ElevatedButton(
                    onPressed: () => handle.start('t'),
                    child: const Text('Start'),
                  ),
                  Showcase.auto(
                    id: 'first',
                    tourId: 't',
                    order: 1,
                    title: 'First',
                    tooltipActions: const [
                      TooltipActionButton(
                        label: 'Next',
                        type: TooltipActionType.next,
                      ),
                    ],
                    child: const Text('First'),
                  ),
                  Showcase.auto(
                    id: 'third',
                    tourId: 't',
                    order: 3,
                    title: 'Third',
                    child: const Text('Third target'),
                  ),
                  const SizedBox(height: 2000),
                  Showcase.auto(
                    id: 'hidden',
                    tourId: 't',
                    order: 2,
                    title: 'Hidden',
                    enableAutoScroll: false,
                    skipIfTargetNotPresent: true,
                    child: const Text('Hidden target'),
                  ),
                ],
              ),
            );
          },
          analytics: TourAnalytics(
            onStepSkipped: (_, stepId) => skippedId = stepId,
          ),
        ),
      );

      await tester.tap(find.text('Start'));
      await tester.pump();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(skippedId, 'hidden');
      expect(handle.controller.activeConfig?.id, 'third');
    });
  });

  group('TooltipActionButton', () {
    testWidgets('hideWhen removes button from tree', (tester) async {
      late IntroduceMeScopeHandle handle;

      await tester.pumpWidget(
        _tourScaffold(
          body: (context) {
            handle = IntroduceMeScope.of(context);
            return Column(
              children: [
                Showcase.auto(
                  id: 'a',
                  tourId: 't',
                  order: 1,
                  title: 'Actions',
                  tooltipActions: [
                    TooltipActionButton(
                      label: 'Hidden on first',
                      hideWhen: (c) => c.isFirst,
                    ),
                    const TooltipActionButton(
                      label: 'Next',
                      type: TooltipActionType.next,
                      filled: true,
                    ),
                  ],
                  child: const Text('Target'),
                ),
                ElevatedButton(
                  onPressed: () => handle.start('t'),
                  child: const Text('Start'),
                ),
              ],
            );
          },
        ),
      );

      await tester.tap(find.text('Start'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Hidden on first'), findsNothing);
      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('outside position renders actions outside decorated box',
        (tester) async {
      late IntroduceMeScopeHandle handle;

      await tester.pumpWidget(
        _tourScaffold(
          body: (context) {
            handle = IntroduceMeScope.of(context);
            return Column(
              children: [
                Showcase.auto(
                  id: 'a',
                  tourId: 't',
                  order: 1,
                  title: 'Outside',
                  tooltipActionConfig: const TooltipActionConfig(
                    position: TooltipActionPosition.outside,
                  ),
                  tooltipActions: const [
                    TooltipActionButton(
                      label: 'Outside next',
                      type: TooltipActionType.next,
                    ),
                  ],
                  child: const Text('Target'),
                ),
                ElevatedButton(
                  onPressed: () => handle.start('t'),
                  child: const Text('Start'),
                ),
              ],
            );
          },
        ),
      );

      await tester.tap(find.text('Start'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Outside next'), findsOneWidget);
      expect(find.byType(DecoratedBox), findsWidgets);
    });
  });

  group('ShowcaseLook', () {
    testWidgets('resolve returns valid colors for all looks', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          home: Builder(
            builder: (context) {
              for (final look in ShowcaseLook.values) {
                final style = ShowcaseLookStyle.resolve(context, look);
                expect(style.tooltipBackgroundColor.a, greaterThan(0));
                expect(style.textColor.a, greaterThan(0));
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      );
    });

    testWidgets('per-step look overrides global theme look', (tester) async {
      late IntroduceMeScopeHandle handle;
      const brutalBg = Color(0xFFFFE347);

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: const [
              IntroduceMeTheme(look: ShowcaseLook.material),
            ],
          ),
          home: IntroduceMeScopeWidget(
            storage: MemoryTourStorage(),
            routeSettleDelay: Duration.zero,
            child: Builder(
              builder: (context) {
                handle = IntroduceMeScope.of(context);
                return Scaffold(
                  body: Column(
                    children: [
                      Showcase.auto(
                        id: 'look',
                        tourId: 't',
                        order: 1,
                        title: 'Look',
                        look: ShowcaseLook.neoBrutalism,
                        child: const Text('Target'),
                      ),
                      ElevatedButton(
                        onPressed: () => handle.start('t'),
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

      await tester.tap(find.text('Start'));
      await tester.pump();
      await tester.pumpAndSettle();

      final decorated =
          tester.widgetList<DecoratedBox>(find.byType(DecoratedBox));
      expect(
        decorated.any(
          (d) =>
              d.decoration is BoxDecoration &&
              (d.decoration as BoxDecoration).color == brutalBg,
        ),
        isTrue,
      );
    });
  });

  group('onDetermineNextStep', () {
    testWidgets('jumps to the returned step index, skipping the middle step',
        (tester) async {
      late IntroduceMeScopeHandle handle;

      await tester.pumpWidget(
        _tourScaffold(
          onDetermineNextStep: (currentStep, currentIndex, steps) {
            if (currentStep?.config.id == 'start') {
              return steps.indexWhere((s) => s.config.id == 'finish');
            }
            return null;
          },
          body: (context) {
            handle = IntroduceMeScope.of(context);
            return Column(
              children: [
                Showcase.auto(
                  id: 'start',
                  tourId: 't',
                  order: 1,
                  title: 'Start',
                  tooltipActions: const [
                    TooltipActionButton(
                      label: 'Next',
                      type: TooltipActionType.next,
                    ),
                  ],
                  child: const Text('Start target'),
                ),
                Showcase.auto(
                  id: 'middle',
                  tourId: 't',
                  order: 2,
                  title: 'Middle',
                  child: const Text('Middle target'),
                ),
                Showcase.auto(
                  id: 'finish',
                  tourId: 't',
                  order: 3,
                  title: 'Finish',
                  child: const Text('Finish target'),
                ),
                ElevatedButton(
                  onPressed: () => handle.start('t'),
                  child: const Text('Start tour'),
                ),
              ],
            );
          },
        ),
      );

      await tester.tap(find.text('Start tour'));
      await tester.pump();
      await tester.pumpAndSettle();
      expect(handle.controller.activeConfig?.id, 'start');

      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(handle.controller.activeConfig?.id, 'finish');
    });

    testWidgets('returning null keeps the normal in-order flow',
        (tester) async {
      late IntroduceMeScopeHandle handle;
      var callbackInvocations = 0;

      await tester.pumpWidget(
        _tourScaffold(
          onDetermineNextStep: (currentStep, currentIndex, steps) {
            callbackInvocations++;
            return null;
          },
          body: (context) {
            handle = IntroduceMeScope.of(context);
            return Column(
              children: [
                Showcase.auto(
                  id: 'a',
                  tourId: 't',
                  order: 1,
                  title: 'A',
                  tooltipActions: const [
                    TooltipActionButton(
                      label: 'Next',
                      type: TooltipActionType.next,
                    ),
                  ],
                  child: const Text('A target'),
                ),
                Showcase.auto(
                  id: 'b',
                  tourId: 't',
                  order: 2,
                  title: 'B',
                  child: const Text('B target'),
                ),
                ElevatedButton(
                  onPressed: () => handle.start('t'),
                  child: const Text('Start tour'),
                ),
              ],
            );
          },
        ),
      );

      await tester.tap(find.text('Start tour'));
      await tester.pump();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(handle.controller.activeConfig?.id, 'b');
      expect(callbackInvocations, greaterThanOrEqualTo(1));
    });

    testWidgets('an out-of-range index ends the tour', (tester) async {
      late IntroduceMeScopeHandle handle;

      await tester.pumpWidget(
        _tourScaffold(
          onDetermineNextStep: (currentStep, currentIndex, steps) {
            // Only override the real advance away from "only" — let the
            // initial presentation of the first step run normally.
            return currentStep == null ? null : 99;
          },
          body: (context) {
            handle = IntroduceMeScope.of(context);
            return Column(
              children: [
                Showcase.auto(
                  id: 'only',
                  tourId: 't',
                  order: 1,
                  title: 'Only',
                  tooltipActions: const [
                    TooltipActionButton(
                      label: 'Next',
                      type: TooltipActionType.next,
                    ),
                  ],
                  child: const Text('Only target'),
                ),
                ElevatedButton(
                  onPressed: () => handle.start('t'),
                  child: const Text('Start tour'),
                ),
              ],
            );
          },
        ),
      );

      await tester.tap(find.text('Start tour'));
      await tester.pump();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(handle.controller.status, TourStatus.completed);
    });
  });

  group('enableAutoScroll', () {
    testWidgets('false does not scroll list automatically', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      late IntroduceMeScopeHandle handle;

      await tester.pumpWidget(
        _tourScaffold(
          enableAutoScroll: false,
          body: (context) {
            handle = IntroduceMeScope.of(context);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              handle.start('t');
            });
            return ListView(
              controller: controller,
              children: [
                for (var i = 0; i < 30; i++)
                  SizedBox(
                    height: 80,
                    child: i == 29
                        ? Showcase.auto(
                            id: 'far',
                            tourId: 't',
                            order: 1,
                            title: 'Far',
                            enableAutoScroll: false,
                            scrollAlignment: 1.0,
                            child: Text('Far target $i'),
                          )
                        : Text('Item $i'),
                  ),
              ],
            );
          },
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.hasClients, isTrue);
      expect(controller.offset, 0);
    });
  });
}
