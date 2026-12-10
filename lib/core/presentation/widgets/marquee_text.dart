import 'dart:async';

import 'package:material_ui/material_ui.dart';

class MarqueeText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final Duration scrollDuration;
  final Duration pauseDuration;

  const MarqueeText({
    required this.text,
    this.style,
    this.scrollDuration = const Duration(seconds: 10),
    this.pauseDuration = const Duration(seconds: 2),
    super.key,
  });

  @override
  State<MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<MarqueeText> {
  late ScrollController _scrollController;
  int _scrollGeneration = 0;
  // Cancellable, unlike Future.delayed, so no timer outlives the widget.
  Timer? _pauseTimer;
  bool? _reduceMotion;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_startScrolling(_scrollGeneration));
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion != null && _reduceMotion != reduceMotion) _restart();
    _reduceMotion = reduceMotion;
  }

  @override
  void didUpdateWidget(MarqueeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text ||
        oldWidget.scrollDuration != widget.scrollDuration ||
        oldWidget.pauseDuration != widget.pauseDuration) {
      _restart();
    }
  }

  void _restart() {
    _scrollGeneration++;
    _pauseTimer?.cancel();
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_startScrolling(_scrollGeneration));
    });
  }

  Future<void> _startScrolling(int generation) async {
    if (!_isCurrentGeneration(generation) || !_scrollController.hasClients) {
      return;
    }

    final maxScrollExtent = _scrollController.position.maxScrollExtent;
    if (maxScrollExtent <= 0) return;

    await _pause();
    if (!_isCurrentGeneration(generation) || !_scrollController.hasClients) {
      return;
    }

    await _scrollController.animateTo(
      maxScrollExtent,
      duration: widget.scrollDuration,
      curve: Curves.linear,
    );

    if (!_isCurrentGeneration(generation)) return;

    await _pause();
    if (!_isCurrentGeneration(generation) || !_scrollController.hasClients) {
      return;
    }

    _scrollController.jumpTo(0);
    unawaited(_startScrolling(generation));
  }

  /// Completes after [MarqueeText.pauseDuration]; never completes if cancelled.
  Future<void> _pause() {
    final completer = Completer<void>();
    _pauseTimer = Timer(widget.pauseDuration, completer.complete);
    return completer.future;
  }

  bool _isCurrentGeneration(int generation) =>
      mounted && generation == _scrollGeneration;

  @override
  void dispose() {
    _scrollGeneration++;
    _pauseTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Reduce Motion: a static, ellipsized line; the full text stays in
    // semantics. Without a scroll client the marquee loop never starts.
    if (_reduceMotion ?? false) {
      return Text(
        widget.text,
        style: widget.style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    return RepaintBoundary(
      child: SingleChildScrollView(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Text(widget.text, style: widget.style, maxLines: 1),
      ),
    );
  }
}
