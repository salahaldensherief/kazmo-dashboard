import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/logo/impact_painter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1750),
    );
    unawaited(_playReveal());
  }

  Future<void> _playReveal() async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      return;
    }
    try {
      await _controller.forward().orCancel;
    } on TickerCanceled {
      // Disposed while another route took over.
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return Directionality(
      textDirection: ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: tokens.canvas,
        body: Center(child: ImpactReveal(animation: _controller)),
      ),
    );
  }
}
