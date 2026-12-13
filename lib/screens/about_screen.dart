import 'package:material_ui/material_ui.dart';

import '../theme/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

const teamMembers = [
  'Yahya Shaalan',
  'Wafaa Ibrahim',
  'Yasin Samy',
  'Mohamed Taha',
];

// Rolls the team in like the end credits of a film.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen>
    with SingleTickerProviderStateMixin {
  late final credits = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      credits.value = 1;
    } else {
      credits.forward();
    }
  }

  @override
  void dispose() {
    credits.dispose();
    super.dispose();
  }

  // The title comes first (slot 0), then each name in its own slot.
  Animation<double> slot(int index) {
    final step = 1 / (teamMembers.length + 2);
    return CurvedAnimation(
      parent: credits,
      curve: Interval(step * index, step * (index + 2), curve: Curves.easeOut),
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
                  child: Column(
                    children: [
                      _Reveal(
                        animation: slot(0),
                        child: Column(
                          children: [
                            Image.asset(AppAssets.emblem, width: 40),
                            const SizedBox(height: AppSpacing.medium),
                            Text(
                              'MADE BY',
                              style: type.labelLarge?.copyWith(
                                color: AppColors.secondaryText,
                                letterSpacing: 4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.extraLarge),
                      for (final (index, name) in teamMembers.indexed)
                        _Reveal(
                          animation: slot(index + 1),
                          child: _CreditName(name, animation: slot(index + 1)),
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

class _Reveal extends StatelessWidget {
  const _Reveal({required this.animation, required this.child});
  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: animation,
    child: SlideTransition(
      position: Tween(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(animation),
      child: child,
    ),
  );
}

// A name with a thin line under it that draws in from the center.
class _CreditName extends StatelessWidget {
  const _CreditName(this.name, {required this.animation});
  final String name;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.medium),
    child: Column(
      children: [
        Text(
          name,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.small),
        SizeTransition(
          sizeFactor: animation,
          axis: Axis.horizontal,
          child: Container(
            width: 56,
            height: 2,
            decoration: BoxDecoration(
              color: AppColors.cyan,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ),
      ],
    ),
  );
}
