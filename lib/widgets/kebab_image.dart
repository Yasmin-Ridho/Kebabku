import 'package:flutter/material.dart';

class KebabImage extends StatelessWidget {
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const KebabImage({Key? key, this.width, this.height, this.fit = BoxFit.cover, this.borderRadius}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(8);
    // Simple kebab icon placeholder that visually replaces images for a mobile-first UI.
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: radius,
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.fastfood,
        size: (height != null) ? (height! * 0.5) : 48,
        color: Colors.brown,
      ),
    );
  }
}
