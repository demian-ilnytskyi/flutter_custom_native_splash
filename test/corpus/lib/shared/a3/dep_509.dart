import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_508.dart';
import 'dep_510.dart';
import 'dep_511.dart';
import 'dep_434.dart';
import 'package:go_router/go_router.dart';

class SearchBody extends StatelessWidget {
  const SearchBody({
    this.isVoiceSearch = false,
    this.audioPath,
    super.key,
  });

  final bool isVoiceSearch;
  final String? audioPath;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchBloc, SearchState>(
      buildWhen: (prev, curr) =>
          prev.sortOrder != curr.sortOrder ||
          prev.voiceStatus != curr.voiceStatus ||
          prev.cards.isEmpty != curr.cards.isEmpty,
      builder: (context, state) {
        return Column(
          children: [
            _SearchTopBarWithController(
              isVoiceSearch: isVoiceSearch,
              sortOrder: state.sortOrder,
              showSort: state.cards.isNotEmpty,
              enabled: !state.voiceStatus.isPolling,
              onChanged: (query) => context
                  .read<SearchBloc>()
                  .add(SearchEvent.queryChanged(query)),
              onSortChanged: (SearchSortOrder order) => context
                  .read<SearchBloc>()
                  .add(SearchEvent.sortChanged(order)),
              onClose: () => context.pop(),
            ),
            const Expanded(child: SearchResults()),
          ],
        );
      },
    );
  }
}

class _SearchTopBarWithController extends StatefulWidget {
  const _SearchTopBarWithController({
    required this.isVoiceSearch,
    required this.sortOrder,
    required this.showSort,
    required this.onChanged,
    required this.onSortChanged,
    required this.onClose,
    this.enabled = true,
  });

  final bool isVoiceSearch;
  final SearchSortOrder sortOrder;
  final bool showSort;
  final void Function(String) onChanged;
  final void Function(SearchSortOrder) onSortChanged;
  final VoidCallback onClose;
  final bool enabled;

  @override
  State<_SearchTopBarWithController> createState() =>
      _SearchTopBarWithControllerState();
}

class _SearchTopBarWithControllerState
    extends State<_SearchTopBarWithController> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SearchBloc, SearchState>(
      listenWhen: (prev, curr) =>
          widget.isVoiceSearch &&
          (prev.voiceKeywords != curr.voiceKeywords ||
              prev.query != curr.query),
      listener: (context, state) {
        if (state.query.isEmpty && state.voiceKeywords.isEmpty) {
          _controller.clear();
        } else if (state.voiceKeywords.isNotEmpty) {
          final text = state.voiceKeywords.firstOrNull ?? '';
          _controller
            ..text = text
            ..selection = TextSelection.collapsed(offset: text.length);
        }
      },
      child: SearchTopBar(
        sortOrder: widget.sortOrder,
        showSort: widget.showSort,
        autoFocus: !widget.isVoiceSearch,
        controller: _controller,
        onChanged: widget.onChanged,
        onSortChanged: widget.onSortChanged,
        onClose: widget.onClose,
        enabled: widget.enabled,
      ),
    );
  }
}
