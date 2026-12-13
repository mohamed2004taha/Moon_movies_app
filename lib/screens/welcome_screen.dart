import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_assets.dart';
import '../theme/app_colors.dart';
import '../widgets/chips/movie_rating_chip.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({required this.onStart, super.key});
  final ValueChanged<BuildContext> onStart;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  /// Moves the poster stack gently up and down.
  late final float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the system setting for reduced motion.
    if (MediaQuery.disableAnimationsOf(context)) {
      float.stop();
    } else if (!float.isAnimating) {
      float.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 438),
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (box.maxHeight - 64).clamp(0, double.infinity),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          Image.asset(
                            AppAssets.horizontalLogo,
                            width: 240,
                            semanticLabel: 'Moon Online',
                          ),
                          const SizedBox(height: 16),
                          Container(
                            width: 64,
                            height: 2,
                            decoration: const BoxDecoration(
                              gradient: AppColors.brandGradient,
                            ),
                          ),
                        ],
                      ),
                      AnimatedBuilder(
                        animation: float,
                        builder: (context, child) => Transform.translate(
                          offset: Offset(
                            0,
                            -8 * math.sin(float.value * math.pi),
                          ),
                          child: child,
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: SizedBox(
                              width: 342,
                              height: 290,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Positioned(
                                    left: 12,
                                    top: 20,
                                    child: _Poster('harbor', -.105),
                                  ),
                                  Positioned(
                                    right: 12,
                                    top: 20,
                                    child: _Poster('crimson', .105),
                                  ),
                                  _Poster('orbital', 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Column(
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Discover Movies.\nExplore More.',
                              textAlign: TextAlign.center,
                              style: type.displayLarge,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Browse trending releases, inspect film details, and curate your personal watchlist.',
                            style: type.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () => widget.onStart(context),
                              iconAlignment: IconAlignment.end,
                              icon: const Icon(Icons.arrow_forward, size: 20),
                              label: const Text('Get Started'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster(this.name, this.angle);
  final String name;
  final double angle;

  @override
  Widget build(BuildContext context) {
    final main = angle == 0;
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: main ? 176 : 144,
        height: main ? 264 : 216,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(main ? 20 : 16),
          border: Border.all(color: main ? AppColors.cyan : AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: Colors.black54,
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/images/$name.jpg', fit: BoxFit.cover),
            if (!main) const ColoredBox(color: Colors.black26),
            if (main) ...[
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.center,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, AppColors.background],
                  ),
                ),
              ),
              const Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Orbital Horizon',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      MovieRatingChip(rating: 8.4),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
