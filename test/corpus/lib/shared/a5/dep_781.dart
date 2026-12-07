import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'dep_638.dart';
import 'dep_782.dart';

class DataLoadExampleBlocProvider extends StatelessWidget {
  const DataLoadExampleBlocProvider({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I.get<DataLoadExampleBloc>(),
      child: child,
    );
  }
}
