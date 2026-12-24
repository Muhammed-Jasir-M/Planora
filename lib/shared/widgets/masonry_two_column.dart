import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/sizes.dart';

/// Keep-style 2-column staggered masonry layout where each card sizes to its content.
class DMasonryTwoColumn extends StatelessWidget {
  const DMasonryTwoColumn({
    super.key,
    required this.children,
    this.spacing = DSizes.sm,
  });

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final left = <Widget>[];
    final right = <Widget>[];

    for (var i = 0; i < children.length; i++) {
      final target = i.isEven ? left : right;
      if (target.isNotEmpty) {
        target.add(SizedBox(height: spacing));
      }
      target.add(children[i]);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: left,
          ),
        ),
        SizedBox(width: spacing),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: right,
          ),
        ),
      ],
    );
  }
}
