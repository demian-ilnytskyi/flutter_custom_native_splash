import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'dep_280.dart';
import 'dep_379.dart';

class FAQBlocProvider extends StatelessWidget {
  const FAQBlocProvider({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => GetIt.I.get<FaqBloc>()),
        BlocProvider(create: (context) => GetIt.I.get<UrlCubit>()),
      ],
      child: child,
    );
  }
}
