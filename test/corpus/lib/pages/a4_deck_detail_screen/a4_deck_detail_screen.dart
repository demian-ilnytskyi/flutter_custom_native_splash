import '../../shared/a4/dep_541.dart';
import '../../shared/a4/dep_547.dart';
import '../../shared/a4/dep_525.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DeckDetailScreen extends StatelessWidget {
  const DeckDetailScreen({
    required this.deckId,
    this.color,
    super.key,
  });

  final int? deckId;
  final int? color;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<DeckDetailBloc>()
        ..add(
          DeckDetailEvent.started(deckId: deckId, color: color),
        ),
      child: DeckDetailBody(deckId: deckId, color: color),
    );
  }
}
