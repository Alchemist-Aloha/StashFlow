import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/data/preferences/shared_preferences_provider.dart';
import '../../../../core/data/preferences/timeout_setting.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/tv/tv_directional_slider.dart';
import '../../../../core/utils/l10n_extensions.dart';

/// Shows and saves a [TimeoutSetting] in five-second steps.
class TimeoutSlider extends ConsumerStatefulWidget {
  const TimeoutSlider({
    super.key,
    required this.setting,
    required this.title,
    required this.subtitle,
  });

  final TimeoutSetting setting;
  final String title;
  final String subtitle;

  @override
  ConsumerState<TimeoutSlider> createState() => _TimeoutSliderState();
}

class _TimeoutSliderState extends ConsumerState<TimeoutSlider> {
  late int _seconds = widget.setting.read(ref.read(sharedPreferencesProvider));

  @override
  Widget build(BuildContext context) {
    final value = context.l10n.duration_seconds_format('$_seconds');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(widget.title)),
            SizedBox(width: context.dimensions.spacingSmall),
            Text(
              value,
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Text(
          widget.subtitle,
          style: context.textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        TvDirectionalSlider(
          child: Slider(
            min: TimeoutSetting.minSeconds.toDouble(),
            max: TimeoutSetting.maxSeconds.toDouble(),
            divisions:
                (TimeoutSetting.maxSeconds - TimeoutSetting.minSeconds) ~/ 5,
            value: _seconds.toDouble(),
            label: value,
            onChanged: (value) => setState(() => _seconds = value.round()),
            onChangeEnd: (value) => ref
                .read(sharedPreferencesProvider)
                .setInt(widget.setting.key, value.round()),
          ),
        ),
      ],
    );
  }
}
