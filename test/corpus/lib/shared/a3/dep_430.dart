import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_431.dart';
import 'package:get_it/get_it.dart';

class BucketBlocProvider extends StatelessWidget {
  const BucketBlocProvider({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GetIt.instance<BucketBloc>()..add(const BucketEvent.started()),
      child: child,
    );
  }
}
