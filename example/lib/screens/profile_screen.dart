import 'package:flutter/material.dart';
import 'package:introduceme/introduceme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Manual Showcase + custom tooltip',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          Center(
            child: Showcase(
              tourId: 'onboarding',
              id: 'avatar',
              order: 15,
              title: 'Your Avatar',
              description:
                  'Showcase (manual) with CircleBorder targetShapeBorder.',
              targetShapeBorder: const CircleBorder(),
              targetPadding: const EdgeInsets.all(4),
              showArrow: true,
              tooltipPlacement: TooltipPlacement.below,
              onTargetClick: () {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Avatar tapped')));
              },
              child: const CircleAvatar(
                radius: 48,
                child: Icon(Icons.person, size: 48),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Showcase.withWidget(
            tourId: 'onboarding',
            id: 'custom-tooltip',
            order: 16,
            container: (context, controller) {
              return Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6C63FF), Color(0xFF3F3D9E)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Custom tooltip',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Showcase.withWidget + TooltipController '
                        '(step ${controller.stepIndex + 1}/${controller.totalSteps})',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (!controller.isFirst)
                            TextButton(
                              onPressed: controller.onPrevious,
                              child: const Text(
                                'Back',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ),
                          const SizedBox(width: 8),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF6C63FF),
                            ),
                            onPressed: controller.onNext,
                            child: Text(controller.isLast ? 'Done' : 'Next'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
            child: const ListTile(
              leading: Icon(Icons.email_outlined),
              title: Text('email@example.com'),
              subtitle: Text('Primary email'),
            ),
          ),
        ],
      ),
    );
  }
}
