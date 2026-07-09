import 'package:flutter/material.dart';
import 'package:introduceme/introduceme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionHeader(context, 'Tooltip basics'),
        Showcase.auto(
          id: 'arrow-demo',
          tourId: 'onboarding',
          order: 0,
          title: 'Arrow Tooltip',
          description:
              'showArrow + TooltipPlacement.below. Footer uses tooltipActions.',
          showArrow: true,
          tooltipPlacement: TooltipPlacement.below,
          targetTooltipGap: 8,
          targetPadding: const EdgeInsets.all(4),
          tooltipActions: const [
            TooltipActionButton(
              label: 'Skip tour',
              type: TooltipActionType.skip,
            ),
            TooltipActionButton(
              label: 'Next',
              type: TooltipActionType.next,
              filled: true,
            ),
          ],
          tooltipActionConfig: const TooltipActionConfig(
            alignment: MainAxisAlignment.spaceBetween,
            gap: 12,
          ),
          child: Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: const ListTile(
              leading: Icon(Icons.arrow_upward),
              title: Text('Arrow + actions'),
              subtitle: Text('Default tooltip with custom footer buttons'),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Showcase.auto(
          id: 'styled-tooltip',
          tourId: 'onboarding',
          order: 9,
          title: 'Styled tooltip',
          description:
              'textColor, titlePadding, descriptionAlignment, targetBorderRadius.',
          textColor: Colors.white,
          titlePadding: const EdgeInsets.only(bottom: 4),
          descriptionAlignment: Alignment.centerLeft,
          tooltipBackgroundColor: const Color(0xFF2D2A4A),
          tooltipBorderRadius: BorderRadius.circular(20),
          targetBorderRadius: BorderRadius.circular(16),
          targetPadding: const EdgeInsets.all(6),
          showArrow: true,
          child: Card(
            child: ListTile(
              leading: Icon(
                Icons.palette_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: const Text('Styled tooltip'),
              subtitle: const Text('Theme overrides + target border radius'),
            ),
          ),
        ),
        const SizedBox(height: 24),
        _sectionHeader(context, 'Placement & animation'),
        Showcase.auto(
          id: 'side-tooltip',
          tourId: 'onboarding',
          order: 8,
          title: 'Side placement',
          description: 'TooltipPlacement.left — horizontal tip with arrow.',
          showArrow: true,
          tooltipPlacement: TooltipPlacement.left,
          disableScaleAnimation: false,
          scaleAnimationDuration: const Duration(milliseconds: 350),
          child: Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonal(
              onPressed: () {},
              child: const Text('Left tooltip'),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Showcase.auto(
          id: 'animations-demo',
          tourId: 'onboarding',
          order: 13,
          title: 'Animations + auto-play',
          description:
              'Opt-in scale + moving animation. autoPlayDelay advances after '
              '3 seconds if you wait.',
          showArrow: true,
          tooltipPlacement: TooltipPlacement.below,
          disableScaleAnimation: false,
          disableMovingAnimation: false,
          movingAnimationDuration: const Duration(milliseconds: 500),
          toolTipSlideEndDistance: 12,
          autoPlayDelay: const Duration(seconds: 3),
          child: Card(
            child: ListTile(
              leading: Icon(
                Icons.animation_outlined,
                color: Theme.of(context).colorScheme.tertiary,
              ),
              title: const Text('Scale & motion'),
              subtitle: const Text('Performance-safe defaults are off'),
            ),
          ),
        ),
        const SizedBox(height: 24),
        _sectionHeader(context, 'Multi-showcase'),
        Row(
          children: [
            Expanded(
              child: Showcase.auto(
                id: 'multi-a',
                tourId: 'onboarding',
                order: 7,
                groupId: 'quick-actions',
                isPrimary: true,
                title: 'Multi showcase',
                description:
                    'groupId highlights both chips. Only isPrimary shows tooltip.',
                showArrow: true,
                tooltipPlacement: TooltipPlacement.right,
                child: Chip(
                  avatar: const Icon(Icons.flash_on, size: 18),
                  label: const Text('Primary'),
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.secondaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Showcase.auto(
                id: 'multi-b',
                tourId: 'onboarding',
                order: 7,
                groupId: 'quick-actions',
                isPrimary: false,
                child: Chip(
                  avatar: const Icon(Icons.star_outline, size: 18),
                  label: const Text('Secondary'),
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.tertiaryContainer,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _sectionHeader(context, 'Overlay effects'),
        Showcase.auto(
          id: 'blur-overlay',
          tourId: 'onboarding',
          order: 10,
          title: 'Blur overlay',
          description:
              'blurValue + overlayOpacity. disableBarrierInteraction blocks '
              'barrier taps — use Next in the tooltip.',
          showArrow: true,
          blurValue: 10,
          overlayOpacity: 0.92,
          disableBarrierInteraction: true,
          tooltipPlacement: TooltipPlacement.below,
          child: Card(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: const ListTile(
              leading: Icon(Icons.blur_on),
              title: Text('Barrier blur'),
              subtitle: Text('blurValue: 10, overlayOpacity: 0.92'),
            ),
          ),
        ),
        const SizedBox(height: 24),
        _sectionHeader(context, 'Dismiss & gestures'),
        Showcase.auto(
          id: 'dismiss-demo',
          tourId: 'onboarding',
          order: 11,
          title: 'disposeOnTap',
          description:
              'Tap the target to dismiss the entire tour (disposeOnTap: true). '
              'Use Replay in Settings to try again.',
          disposeOnTap: true,
          showArrow: true,
          onTargetClick: () => _snack(context, 'disposeOnTap → dismiss tour'),
          child: Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: ListTile(
              leading: Icon(
                Icons.exit_to_app,
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
              title: const Text('Tap to dismiss tour'),
              subtitle: const Text('disposeOnTap: true'),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Showcase.auto(
          id: 'gestures-demo',
          tourId: 'onboarding',
          order: 12,
          title: 'Gestures',
          description:
              'Try tap, double-tap, and long-press on the target. '
              'Barrier tap logs then dismisses.',
          showArrow: true,
          onStart: () => debugPrint('gestures-demo onStart'),
          onComplete: () => debugPrint('gestures-demo onComplete'),
          onTargetClick: () => _snack(context, 'onTargetClick'),
          onTargetDoubleTap: () => _snack(context, 'onTargetDoubleTap'),
          onTargetLongPress: () => _snack(context, 'onTargetLongPress'),
          onToolTipClick: () => _snack(context, 'onToolTipClick → next'),
          onBarrierClick: () => _snack(context, 'onBarrierClick → dismiss'),
          onTargetRectUpdate: (rect) => debugPrint('gestures-demo rect: $rect'),
          child: Card(
            child: ListTile(
              leading: Icon(
                Icons.touch_app,
                color: Theme.of(context).colorScheme.error,
              ),
              title: const Text('Gesture callbacks'),
              subtitle: const Text('Tap / double-tap / long-press me'),
            ),
          ),
        ),
        const SizedBox(height: 24),
        _sectionHeader(context, 'Extension & scroll'),
        ...List.generate(30, (index) {
          if (index == 15) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child:
                  ListTile(
                    leading: const Icon(Icons.star, color: Colors.amber),
                    title: const Text('Featured Item'),
                    subtitle: const Text('Hidden in list — auto-scroll demo'),
                  ).introduceMe(
                    id: 'featured-item',
                    tourId: 'onboarding',
                    order: 6,
                    title: 'Lazy list target',
                    description:
                        '.introduceMe(auto: true) + Scrollable.ensureVisible.',
                    auto: true,
                  ),
            );
          }

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text('Item ${index + 1}'),
              subtitle: Text('Sample list item #$index'),
            ),
          );
        }),
      ],
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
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

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
    );
  }
}
