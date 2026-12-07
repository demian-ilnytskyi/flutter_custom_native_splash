import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CardListWidget extends StatefulWidget {
  const CardListWidget({
    required this.cards,
    required this.hasMoreCards,
    required this.hasError,
    super.key,
    this.failure,
  });
  final List<DeckManualCard> cards;
  final bool hasMoreCards;
  final SomeFailure? failure;
  final bool hasError;

  @override
  State<CardListWidget> createState() => _CardListWidgetState();
}

class _CardListWidgetState extends State<CardListWidget> {
  late final ScrollController _scrollController;
  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients || widget.hasError) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (maxScroll - currentScroll <= Config.kPaginationScrollThreshold) {
      context.read<EditDeckBloc>().add(const EditDeckEvent.loadMoreCards());
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        bottom: 156.h,
      ),
      itemCount: widget.cards.length +
          (widget.hasMoreCards || widget.hasError ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= widget.cards.length) {
          if (widget.hasError) {
            return TryAgainWidget(
              failure: widget.failure,
              onPressed: () {
                context
                    .read<EditDeckBloc>()
                    .add(const EditDeckEvent.loadMoreCards());
              },
            );
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        }
        final card = widget.cards[index];
        return Container(
          height: 84.h,
          alignment: Alignment.topCenter,
          child: DeckCard(
            name: card.name,
            description: card.description,
            leadingText: card.leadingText,
            imageUrl: card.imageUrl,
            type: card.type,
            onEdit: () => AddEditCardBottomSheet.showForEdit(
              context,
              card: card,
            ),
          ),
        );
      },
    );
  }
}
