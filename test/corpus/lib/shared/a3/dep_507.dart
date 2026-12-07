import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_508.dart';
import 'package:get_it/get_it.dart';

class SearchBlocProvider extends StatelessWidget {
  const SearchBlocProvider({
    required this.isVoiceSearch,
    required this.child,
    super.key,
  });

  final Widget child;
  final bool isVoiceSearch;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey(isVoiceSearch),
      create: (_) => GetIt.I<SearchBloc>()
        ..add(
          SearchEvent.started(
            isVoiceSearch: isVoiceSearch,
          ),
        ),
      child: child,
    );
  }
}
