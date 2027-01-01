import 'package:flutter/material.dart';

/// Shared, short fade/slide route transition. Subclasses only choose direction.
class AppPageTransition extends PageRouteBuilder {
  AppPageTransition(this.page, this.begin)
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 250),
          reverseTransitionDuration: const Duration(milliseconds: 180),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOut,
              reverseCurve: Curves.easeIn,
            );
            final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
            final directionalBegin = begin.dx == 0 || !isRtl
                ? begin
                : Offset(-begin.dx, begin.dy);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: directionalBegin,
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );

  final Widget page;
  final Offset begin;
}

class BottomToTopTransition extends AppPageTransition {
  BottomToTopTransition(Widget page) : super(page, const Offset(0, 0.08));
}

class TopToBottomTransition extends AppPageTransition {
  TopToBottomTransition(Widget page) : super(page, const Offset(0, -0.08));
}

class SwitchTransition extends AppPageTransition {
  SwitchTransition(Widget page) : super(page, Offset.zero);
}

class LeftToRightTransition extends AppPageTransition {
  LeftToRightTransition(Widget page) : super(page, const Offset(-0.08, 0));
}

class RightToLeftTransition extends AppPageTransition {
  RightToLeftTransition(Widget page) : super(page, const Offset(0.08, 0));
}
