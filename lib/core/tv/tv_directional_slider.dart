import 'package:material_ui/material_ui.dart';

import 'android_tv_provider.dart';

/// Preserves Material slider behavior, but lets D-pad Up/Down move focus on TV.
class TvDirectionalSlider extends StatelessWidget {
  const TvDirectionalSlider({required this.child, super.key});

  final Slider child;

  @override
  Widget build(BuildContext context) {
    if (!AndroidTvScope.of(context)) return child;

    return MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(navigationMode: NavigationMode.directional),
      child: child,
    );
  }
}
