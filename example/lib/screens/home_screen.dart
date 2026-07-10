import 'package:flutter/material.dart';
import 'package:introduceme/introduceme.dart';

import '../branding.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.scrollController});

  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      children: [
        _brandingHeader(context),
        const SizedBox(height: 16),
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
        const SizedBox(height: 12),
        // Semantics disabled here for contrast only — default scope value is true.
        Showcase.auto(
          id: 'semantics-off',
          tourId: 'onboarding',
          order: 19,
          title: 'Semantics off',
          description:
              'enableSemantics: false — screen readers skip this step label. '
              'Default is true at scope level.',
          enableSemantics: false,
          showArrow: true,
          child: Card(
            child: ListTile(
              leading: Icon(
                Icons.accessibility_new,
                color: Theme.of(context).colorScheme.outline,
              ),
              title: const Text('Semantics comparison'),
              subtitle: const Text('VoiceOver / TalkBack will not read this step'),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Showcase.auto(
          id: 'styled-actions',
          tourId: 'onboarding',
          order: 20,
          title: 'Styled actions',
          description:
              'Per-button backgroundColor/textStyle, hideWhen on Previous, '
              'TooltipActionPosition.outside.',
          showArrow: true,
          tooltipActionConfig: const TooltipActionConfig(
            position: TooltipActionPosition.outside,
            alignment: MainAxisAlignment.spaceBetween,
          ),
          tooltipActions: [
            TooltipActionButton(
              label: 'Previous',
              type: TooltipActionType.custom,
              hideWhen: (c) => c.isFirst,
            ),
            const TooltipActionButton(
              label: 'Skip',
              type: TooltipActionType.skip,
              backgroundColor: Color(0x33FFFFFF),
            ),
            const TooltipActionButton(
              label: 'Next',
              type: TooltipActionType.next,
              filled: true,
              backgroundColor: Color(0xFF7C4DFF),
              textStyle: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
          child: Card(
            child: ListTile(
              leading: Icon(
                Icons.smart_button_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: const Text('Styled action buttons'),
              subtitle: const Text('Outside footer + hideWhen predicate'),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Showcase.auto(
          id: 'look-override',
          tourId: 'onboarding',
          order: 21,
          title: 'Look override',
          description:
              'look: ShowcaseLook.neoBrutalism — overrides the global look '
              'from Settings for this step only.',
          look: ShowcaseLook.neoBrutalism,
          showArrow: true,
          child: Card(
            child: ListTile(
              leading: Icon(
                Icons.format_paint,
                color: Theme.of(context).colorScheme.tertiary,
              ),
              title: const Text('Per-step look'),
              subtitle: const Text('neoBrutalism wins over Settings dropdown'),
            ),
          ),
        ),
        const SizedBox(height: 24),
        _sectionHeader(context, 'Placement & animation'),
        Align(
          alignment: Alignment.centerRight,
          child: Showcase.auto(
            id: 'side-tooltip',
            tourId: 'onboarding',
            order: 8,
            title: 'Side placement',
            description:
                'TooltipPlacement.left — target on the right edge; the card '
                'shrinks to fit the remaining space.',
            showArrow: true,
            tooltipPlacement: TooltipPlacement.left,
            disableScaleAnimation: false,
            scaleAnimationDuration: const Duration(milliseconds: 350),
            child: FilledButton.tonal(
              onPressed: () {},
              child: const Text('Left tooltip'),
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
                    'groupId highlights both chips. Only isPrimary shows '
                    'tooltip (TooltipPlacement.above).',
                showArrow: true,
                tooltipPlacement: TooltipPlacement.above,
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
          scrollAlignment: 0.2,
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
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.star, color: Colors.amber),
            title: const Text('Featured Item'),
            subtitle: const Text('Scroll target — follows animations'),
          ).introduceMe(
            id: 'featured-item',
            tourId: 'onboarding',
            order: 14,
            title: 'Lazy list target',
            description:
                '.introduceMe(auto: true) + Scrollable.ensureVisible. '
                'Registered before auto-play advances here.',
            auto: true,
          ),
        ),
        const SizedBox(height: 24),
        _sectionHeader(context, 'Extension & scroll'),
        ...List.generate(30, (index) {
          if (index == 12) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Showcase.auto(
                id: 'manual-scroll-item',
                tourId: 'onboarding',
                order: 22,
                title: 'Manual scroll',
                description:
                    'enableAutoScroll: false — scroll this target into view '
                    'yourself (see onStepShown in main.dart).',
                enableAutoScroll: false,
                showArrow: true,
                child: const ListTile(
                  leading: Icon(Icons.swipe_vertical),
                  title: Text('Manual scroll target'),
                  subtitle: Text('Auto-scroll disabled for this step'),
                ),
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

  Widget _brandingHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      color: isDark ? Colors.black : const Color(0xFF0A0A0A),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          children: [
            AnonimeactBranding.logoSmallImage(height: 36),
            const SizedBox(height: 12),
            Text(
              'Introduce Me Example by anonimeact',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AnonimeactBranding.primaryCyan.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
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
