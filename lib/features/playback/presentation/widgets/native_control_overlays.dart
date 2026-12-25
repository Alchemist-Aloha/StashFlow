part of 'native_video_controls.dart';

extension _ControlOverlays on _NativeVideoControlsState {
  Widget _buildEdgeGradientOverlay({
    required bool isFullScreen,
    required bool atBottom,
  }) {
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: _controlsVisible ? 1 : 0,
        duration: const Duration(milliseconds: 180),
        child: Container(
          key: Key(
            '${isFullScreen ? 'fullscreen' : 'inline'}_video_${atBottom ? 'bottom' : 'top'}_gradient',
          ),
          height: isFullScreen ? 124 : 88,
          decoration: BoxDecoration(
            gradient: playerEdgeGradient(atBottom: atBottom),
          ),
        ),
      ),
    );
  }

  Widget _buildSeekFeedbackOverlay(ColorScheme colorScheme) {
    final dimensions = context.dimensions;
    final scale = dimensions.fontSizeFactor;
    final seconds = _seekFeedbackSeconds;
    final isVisible = seconds != null;
    final effectiveSeconds = seconds ?? 0;
    final isForward = effectiveSeconds > 0;
    final isBackward = effectiveSeconds < 0;

    final icon = isForward
        ? Icons.fast_forward_rounded
        : isBackward
        ? Icons.fast_rewind_rounded
        : Icons.drag_indicator_rounded;
    final label = isForward
        ? '+${effectiveSeconds}s'
        : isBackward
        ? '${effectiveSeconds}s'
        : '0s';

    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: isVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: AnimatedScale(
          scale: isVisible ? 1.0 : 0.96,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          child: FrostedSurface(
            key: const Key('video_seek_feedback'),
            blurSigma: isVisible ? AppTheme.frostedBlurSigma : 0,
            constraints: BoxConstraints(minHeight: dimensions.buttonHeight),
            padding: EdgeInsets.symmetric(
              horizontal: dimensions.spacingMedium,
              vertical: dimensions.spacingSmall,
            ),
            borderRadius: BorderRadius.circular(dimensions.spacingMedium),
            // Media chrome keeps the player's dark tint rather than the theme
            // surface: it must hold white type over any frame of the video.
            tint: Colors.black.withValues(alpha: 0.55),
            border: Border.all(color: Colors.white.withAlpha(36)),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: colorScheme.primary, size: 20 * scale),
                SizedBox(width: dimensions.spacingSmall),
                Text(
                  label,
                  style: context.textTheme.labelLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopVolumeControl(
    BuildContext context,
    ColorScheme colorScheme,
  ) {
    final desktopSettings = ref.watch(desktopSettingsProvider);
    final isMuted = desktopSettings.isMuted;
    final volume = desktopSettings.volume;

    IconData iconData = Icons.volume_up_rounded;
    if (isMuted || volume == 0) {
      iconData = Icons.volume_off_rounded;
    } else if (volume < 0.5) {
      iconData = Icons.volume_down_rounded;
    }

    return MouseRegion(
      onEnter: (_) => _updateControls(() => _showVolumeSlider = true),
      onExit: (_) => _updateControls(() => _showVolumeSlider = false),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: isMuted
                ? context.l10n.common_unmute
                : context.l10n.common_mute,
            style: playerOverlayButtonStyle(context),
            icon: Icon(iconData),
            onPressed: () {
              unawaited(ref.read(playerStateProvider.notifier).toggleMute());
              _showControlsTemporarily();
            },
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: _showVolumeSlider ? 100 : 0,
            curve: Curves.easeInOut,
            child: Visibility(
              visible: _showVolumeSlider,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 2,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 12,
                  ),
                  activeTrackColor: colorScheme.primary,
                  inactiveTrackColor: colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.25,
                  ),
                  thumbColor: colorScheme.primary,
                ),
                child: Slider(
                  value: volume,
                  onChanged: (v) {
                    unawaited(
                      ref.read(playerStateProvider.notifier).setVolume(v),
                    );
                    _showControlsTemporarily();
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showVolumeOverlay() {
    if (!mounted) return;
    final desktopSettings = ref.read(desktopSettingsProvider);
    final volume = desktopSettings.volume;
    final isMuted = desktopSettings.isMuted;

    IconData iconData = Icons.volume_up_rounded;
    if (isMuted || volume == 0) {
      iconData = Icons.volume_off_rounded;
    } else if (volume < 0.5) {
      iconData = Icons.volume_down_rounded;
    }

    _showFeedback(
      iconData,
      isMuted ? context.l10n.common_mute : '${(volume * 100).round()}%',
    );
  }

  Widget _buildSpeedSliderPanel(ColorScheme colorScheme, double playbackSpeed) {
    if (!_showSpeedSlider) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 8, right: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: context.l10n.common_reset_to_1x,
            style: playerOverlayButtonStyle(context),
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              unawaited(widget.controller.player.setRate(1.0));
              _showControlsTemporarily();
            },
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TvSliderWrapper(
              value: playbackSpeed.clamp(0.25, 3.0),
              min: 0.25,
              max: 3.0,
              step: 0.25,
              onChanged: (v) {
                unawaited(widget.controller.player.setRate(v));
                _showControlsTemporarily();
              },
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 2,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 12,
                  ),
                  activeTrackColor: colorScheme.primary,
                  inactiveTrackColor: colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.25,
                  ),
                  thumbColor: colorScheme.primary,
                ),
                child: Slider(
                  value: playbackSpeed.clamp(0.25, 3.0),
                  min: 0.25,
                  max: 3.0,
                  divisions: 11,
                  onChanged: (v) {
                    unawaited(widget.controller.player.setRate(v));
                    _showControlsTemporarily();
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: context.l10n.common_close,
            style: playerOverlayButtonStyle(context),
            icon: const Icon(Icons.close_rounded),
            onPressed: () {
              _updateControls(() => _showSpeedSlider = false);
              _showControlsTemporarily();
            },
          ),
        ],
      ),
    );
  }
}
