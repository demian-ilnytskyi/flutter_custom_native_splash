import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class FaqBloc extends SafeBloc<FaqEvent, FaqState> {
  FaqBloc({required ISupportRepository supportRepository})
      : _supportRepository = supportRepository,
        super(const FaqState()) {
    on<FaqEvent>(_onLoadMore);

    add(const FaqEvent.loadMore());
  }
  final ISupportRepository _supportRepository;

  int? _firstLoadCount;

  Future<void> _onLoadMore(FaqEvent event, Emitter<FaqState> emit) async {
    if (state.status == LoadingStatus.loading) return;
    if (!state.hasMore && !event.refresh) return;

    if (event.refresh) {
      emit(
        state.copyWith(status: LoadingStatus.loading, faqs: [], hasMore: true),
      );
    } else {
      emit(state.copyWith(status: LoadingStatus.loading));
    }

    final result = await _supportRepository.getFaqs(offset: state.faqs.length);
    result.fold(
      (l) => emit(state.copyWith(status: LoadingStatus.error, failure: l)),
      (faqs) {
        if (event.refresh || _firstLoadCount == null) {
          _firstLoadCount = faqs.length;
        }
        emit(
          state.copyWith(
            status: LoadingStatus.loaded,
            faqs: [...state.faqs, ...faqs],
            hasMore: faqs.length >= (_firstLoadCount ?? 1) && faqs.length > 15,
          ),
        );
      },
    );
  }
}
