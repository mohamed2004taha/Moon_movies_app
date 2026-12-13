import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Edit to change who appears on the About screen, in this order.
const teamMembers = ['Yahya', 'Wafaa', 'Yassin', 'Mohamed'];

/// The team, introduced one by one.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen>
    with TickerProviderStateMixin {
  /// Plays once: each member fades and slides in during their own slice.
  late final entrance = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 500 + 250 * teamMembers.length),
  );

  /// Loops: a light sweep around every avatar.
  late final glow = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      entrance.value = 1;
      glow.stop();
    } else {
      entrance.forward();
      if (!glow.isAnimating) glow.repeat();
    }
  }

  @override
  void dispose() {
    entrance.dispose();
    glow.dispose();
    super.dispose();
  }

  /// The part of [entrance] in which member [index] appears.
  Animation<double> slice(int index) {
    final step = 1 / (teamMembers.length + 1);
    return CurvedAnimation(
      parent: entrance,
      curve: Interval(
        step * index,
        step * (index + 2),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Our Team')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.extraLarge),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.large,
                    runSpacing: AppSpacing.large,
                    children: [
                      for (final (index, name) in teamMembers.indexed)
                        _Entrance(
                          animation: slice(index),
                          child: _MemberCard(name: name, glow: glow),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Text(
                'Movie data from TMDB. This product uses the TMDB API but '
                'is not endorsed or certified by TMDB.',
                textAlign: TextAlign.center,
                style: type.bodySmall?.copyWith(
                  fontWeight: FontWeight.w300,
                  color: AppColors.mutedText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Entrance extends StatelessWidget {
  const _Entrance({required this.animation, required this.child});
  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: animation,
    child: SlideTransition(
      position: Tween(
        begin: const Offset(0, 0.25),
        end: Offset.zero,
      ).animate(animation),
      child: child,
    ),
  );
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.name, required this.glow});
  final String name;
  final Animation<double> glow;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 132,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.extraLarge),
        child: Column(
          children: [
            _Avatar(initial: name.characters.first, glow: glow),
            const SizedBox(height: AppSpacing.medium),
            Text(name, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    ),
  );
}

/// The member's initial in a circle ringed by a slowly turning gradient.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.initial, required this.glow});
  final String initial;
  final Animation<double> glow;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: glow,
    builder: (context, child) => Container(
      width: 76,
      height: 76,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: SweepGradient(
          transform: GradientRotation(glow.value * 2 * math.pi),
          colors: const [AppColors.primary, AppColors.cyan, AppColors.primary],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.cyan.withValues(
              alpha: 0.15 + 0.2 * math.sin(glow.value * math.pi),
            ),
            blurRadius: 18,
          ),
        ],
      ),
      child: child,
    ),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primarySurface,
      ),
      child: Center(
        child: Text(
          initial,
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(color: AppColors.cyan),
        ),
      ),
    ),
  );
}
