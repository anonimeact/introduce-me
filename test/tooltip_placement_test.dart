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
}
