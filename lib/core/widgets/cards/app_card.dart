import 'package:flutter/material.dart';
import '../../theme/app_decoration.dart';
import '../../theme/app_spacing.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool elevated;
  final VoidCallback? onTap;
  final Color? backgroundColor;

  const AppCard({
    super.key,
    required this.child,
    this.padding = AppSpacing.p20,
    this.elevated = false,
    this.onTap,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    BoxDecoration decoration = elevated 
      ? AppDecoration.elevatedCard 
      : AppDecoration.card;

    if (backgroundColor != null) {
      decoration = decoration.copyWith(color: backgroundColor);
    }

    Widget card = Container(
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: decoration.borderRadius as BorderRadius?,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );

    return card;
  }
}
