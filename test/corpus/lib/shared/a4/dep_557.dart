import 'dep_552.dart';
import 'dep_553.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class DiscoverBlocProvider extends StatelessWidget {
  const DiscoverBlocProvider({
    required this.child,
    this.showInitialLoading = true,
    super.key,
  });
  final Widget child;
  final bool showInitialLoading;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I.get<DiscoverBloc>()
        ..add(DiscoverStarted(showLoading: showInitialLoading)),
      child: child,
    );
  }
}
