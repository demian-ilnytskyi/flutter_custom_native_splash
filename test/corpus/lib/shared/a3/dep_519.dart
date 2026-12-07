import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_515.dart';
import 'dep_434.dart';

class SingleBucketBlocProvider extends StatelessWidget {
  const SingleBucketBlocProvider({
    required this.child,
    required this.id,
    super.key,
  });

  final Widget child;
  final int id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<SingleBucketBloc>(param1: id)
        ..add(
          const SingleBucketEvent.started(),
        ),
      child: child,
    );
  }
}
