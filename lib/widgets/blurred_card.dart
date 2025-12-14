import 'dart:ui';

import 'package:flutter/material.dart';

/// A reusable blurred, translucent card used for neo-brutalist / dark gradient UI.
class BlurredCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final double blurSigma;
  final Color? color;
  final BoxConstraints? constraints;

  const BlurredCard({
    Key? key,
    required this.child,
    this.padding,
    this.borderRadius,
    this.blurSigma = 8.0,
    this.color,
    this.constraints,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final borderRadius = this.borderRadius ?? BorderRadius.circular(12);
    final bgColor = color ?? Colors.white.withOpacity(0.04);
    final borderColor = Theme.of(context).colorScheme.secondary.withOpacity(0.45);

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          constraints: constraints,
          padding: padding,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: borderRadius,
            border: Border.all(color: borderColor, width: 1.2),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.35), blurRadius: 8, offset: const Offset(0, 4)),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
