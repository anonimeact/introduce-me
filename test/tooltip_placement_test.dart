import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:introduceme/introduceme.dart';

void main() {
  testWidgets('isTargetRendered is true for mounted showcase', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: IntroduceMeScopeWidget(
          scopeName: 'test',
          storage: MemoryTourStorage(),
          child: Scaffold(
            body: Showcase.auto(
              id: 'btn',
              tourId: 't',
              order: 1,
              title: 'Button',
              description: 'Tap me',
              child: const Text('Target'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scope = IntroduceMeScope.getNamed('test')!;
    await scope.start('t');
    await tester.pump();
    await tester.pumpAndSettle();

    expect(scope.isTargetRendered(), isTrue);
    expect(scope.isTargetRendered('btn'), isTrue);
    expect(scope.isTargetRendered('missing'), isFalse);
  });

  testWidgets('custom tooltip actions render labels', (tester) async {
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
                      id: 'a',
                      tourId: 't',
                      order: 1,
                      title: 'Hello',
                      description: 'World',
                      tooltipActions: const [
                        TooltipActionButton(
                          label: 'CustomNext',
                          type: TooltipActionType.next,
                          filled: true,
                        ),
                      ],
                      child: const Icon(Icons.star),
                    ),
                    ElevatedButton(
                      onPressed: () => IntroduceMeScope.of(context).start('t'),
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
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('CustomNext'), findsOneWidget);
    expect(find.text('Hello'), findsOneWidget);
  });

  testWidgets('groupId activates multiple registrations', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: IntroduceMeScopeWidget(
          scopeName: 'group',
          storage: MemoryTourStorage(),
          child: Builder(
            builder: (context) {
              return Scaffold(
                body: Column(
                  children: [
                    const Row(
                      children: [
                        Showcase.auto(
                          id: 'g1',
                          tourId: 't',
                          order: 1,
                          groupId: 'g',
                          isPrimary: true,
                          title: 'Group',
                          description: 'Two targets',
                          child: Text('A'),
                        ),
                        Showcase.auto(
                          id: 'g2',
                          tourId: 't',
                          order: 1,
                          groupId: 'g',
                          isPrimary: false,
                          child: Text('B'),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () => IntroduceMeScope.of(context).start('t'),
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
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pumpAndSettle();

    final scope = IntroduceMeScope.getNamed('group')!;
    expect(scope.controller.activeRegistrations.length, 2);
    expect(scope.controller.activeRegistration?.effectiveId, 'g1');
    expect(find.text('Group'), findsOneWidget);
  });

  testWidgets('left placement keeps tooltip within screen bounds',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: IntroduceMeScopeWidget(
          scopeName: 'side',
          storage: MemoryTourStorage(),
          child: Builder(
            builder: (context) {
              return Scaffold(
                body: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Showcase.auto(
                        id: 'side',
                        tourId: 't',
                        order: 1,
                        title: 'Side placement',
                        description:
                            'TooltipPlacement.left with a long description '
                            'that must wrap instead of overflowing.',
                        showArrow: true,
                        tooltipPlacement: TooltipPlacement.left,
                        child: FilledButton(
                          onPressed: () {},
                          child: const Text('Target'),
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => IntroduceMeScope.of(context).start('t'),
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
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Side placement'), findsOneWidget);

    final titleRect = tester.getRect(find.text('Side placement'));
    expect(titleRect.left, greaterThanOrEqualTo(0));
    expect(titleRect.right, lessThanOrEqualTo(390));
    expect(titleRect.width, greaterThan(0));

    final descRect = tester.getRect(find.textContaining('must wrap'));
    expect(descRect.left, greaterThanOrEqualTo(0));
    expect(descRect.right, lessThanOrEqualTo(390));
  });

  testWidgets('blur overlay keeps tooltip visible on screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          extensions: const [
            IntroduceMeTheme(
              barrierColor: Color(0xB3000000),
              tooltipBackgroundColor: Color(0xFF1E1E2E),
            ),
          ],
        ),
        home: IntroduceMeScopeWidget(
          scopeName: 'blur',
          storage: MemoryTourStorage(),
          child: Builder(
            builder: (context) {
              return Scaffold(
                body: Column(
                  children: [
                    const SizedBox(height: 200),
                    Showcase.auto(
                      id: 'blur-overlay',
                      tourId: 't',
                      order: 1,
                      title: 'Blur overlay',
                      description:
                          'blurValue + overlayOpacity should not hide the '
                          'tooltip card.',
                      showArrow: true,
                      blurValue: 10,
                      overlayOpacity: 0.92,
                      disableBarrierInteraction: true,
                      tooltipPlacement: TooltipPlacement.below,
                      disableAnimation: true,
                      child: const Card(
                        child: ListTile(title: Text('Barrier blur')),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => IntroduceMeScope.of(context).start('t'),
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
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Blur overlay'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsWidgets);

    final titleRect = tester.getRect(find.text('Blur overlay'));
    expect(titleRect.top, greaterThanOrEqualTo(0));
    expect(titleRect.bottom, lessThanOrEqualTo(800));
    expect(titleRect.width, greaterThan(0));
    expect(titleRect.height, greaterThan(0));
  });
}
