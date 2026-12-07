import 'dep_569.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class DiscoverCategoryDetaileBlocProvider extends StatelessWidget {
  const DiscoverCategoryDetaileBlocProvider({
    required this.child,
    required this.categoryId,
    required this.itemId,
    super.key,
  });
  final Widget child;
  final String categoryId;
  final String itemId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I.get<DiscoverCategoryDetailBloc>()
        ..add(
          DiscoverCategoryDetailEvent.started(
            categoryId: categoryId,
            itemId: itemId,
          ),
        ),
      child: child,
    );
  }
}
