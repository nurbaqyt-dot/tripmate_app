import 'package:flutter/material.dart';

/// A short staggered entrance that becomes immediate when reduced motion is on.
class CascadeReveal extends StatefulWidget {
  const CascadeReveal({required this.child, this.index = 0, super.key});

  final Widget child;
  final int index;

  @override
  State<CascadeReveal> createState() => _CascadeRevealState();
}

class _CascadeRevealState extends State<CascadeReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _offset;
  bool? _reducedMotion;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 780),
    );
    _configureAnimation();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reducedMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (_reducedMotion == reducedMotion) return;
    _reducedMotion = reducedMotion;
    if (reducedMotion) {
      _controller.stop();
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant CascadeReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index && _reducedMotion != true) {
      _configureAnimation();
      _controller.forward(from: 0);
    }
  }

  void _configureAnimation() {
    final start = (widget.index * 0.09).clamp(0.0, 0.72).toDouble();
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, 1, curve: Curves.easeOutCubic),
    );
    _opacity = curve;
    _offset = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(curve);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) => Opacity(
      opacity: _opacity.value,
      child: FractionalTranslation(translation: _offset.value, child: child),
    ),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
