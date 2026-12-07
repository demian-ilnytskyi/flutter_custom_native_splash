import 'package:flutter/material.dart';
import '../../shared/a3/dep_507.dart';
import '../../shared/a3/dep_509.dart';
import '../../shared/a3/dep_434.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({this.isVoiceSearch = false, super.key});

  final bool isVoiceSearch;

  @override
  Widget build(BuildContext context) {
    return SearchBlocProvider(
      isVoiceSearch: isVoiceSearch,
      child: AppScaffold(
        showSearch: false,
        bottomSafeArea: false,
        body: SearchBody(isVoiceSearch: isVoiceSearch),
      ),
    );
  }
}
