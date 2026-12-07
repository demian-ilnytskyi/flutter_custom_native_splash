import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'dep_280.dart';

class HelpCenterBlocProvider extends StatelessWidget {
  const HelpCenterBlocProvider({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I.get<UrlCubit>(),
      child: child,
    );
  }
}
