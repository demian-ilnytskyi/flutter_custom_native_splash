import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_442.dart';
import 'dep_434.dart';

class CardDetailsBlocProvider extends StatelessWidget {
  const CardDetailsBlocProvider({
    required this.cardId,
    required this.child,
    super.key,
  });

  final int cardId;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<CardDetailsBloc>(
            param1: cardId,
          )..add(const CardDetailsEvent.started()),
        ),
        BlocProvider(
          create: (context) => getIt<UrlCubit>(),
        ),
        BlocProvider(
          create: (_) => getIt<EditCardCubit>(),
        ),
      ],
      child: child,
    );
  }
}
