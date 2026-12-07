import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_462.dart';
import 'package:get_it/get_it.dart';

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
