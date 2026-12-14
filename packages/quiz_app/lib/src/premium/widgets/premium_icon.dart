import 'package:flutter/material.dart';

/// The icon of Premium, a medal. Every Premium mark draws it through here, so
/// changing it changes them all.
///
/// Without [size] or [color] it takes the surrounding `IconTheme`'s, like
/// [Icon].
class PremiumIcon extends StatelessWidget {
  const PremiumIcon({super.key, this.size, this.color});

  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.workspace_premium_outlined, size: size, color: color);
  }
}
