import 'package:flutter/widgets.dart';

/// Marks a subtree of the Flutter splash screen that must be skipped when the
/// native iOS/Android splash is generated (similar to `Skeleton.ignore` from
/// `skeletonizer`). At runtime it simply renders [child].
class SplashIgnore extends StatelessWidget {
  const SplashIgnore({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
