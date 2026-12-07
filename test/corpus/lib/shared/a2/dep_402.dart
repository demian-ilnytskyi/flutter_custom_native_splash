import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'dep_398.dart';

class LikesBlocProvider extends StatelessWidget {
  const LikesBlocProvider({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I.get<LikesWatcherBloc>(),
      lazy: false,
      child: child,
    );
  }
}
