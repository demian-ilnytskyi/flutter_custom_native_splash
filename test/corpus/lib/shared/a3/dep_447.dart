import 'package:freezed_annotation/freezed_annotation.dart';
import 'dep_434.dart';
import 'package:injectable/injectable.dart';

part 'dep_448.dart';
part 'dep_449.dart';

@injectable
class FileOperationsCubit extends SafeCubit<FileOperationsState> {
  FileOperationsCubit({
    required ICardsRepository cardsRepository,
    required IUrlRepository urlRepository,
    @factoryParam required int cardId,
  })  : _cardsRepository = cardsRepository,
        _urlRepository = urlRepository,
        _cardId = cardId,
        super(FileOperationsState.initial());

  final ICardsRepository _cardsRepository;
  final IUrlRepository _urlRepository;
  final int _cardId;

  Future<void> deleteFile() async {
    emit(const FileOperationsState(deleteStatus: LoadingStatus.loading));

    final result = await _cardsRepository.deleteCardFile(cardId: _cardId);

    result.fold(
      (failure) => emit(
        FileOperationsState(
          deleteStatus: LoadingStatus.error,
          deleteFailure: failure,
        ),
      ),
      (_) => emit(
        const FileOperationsState(deleteStatus: LoadingStatus.loaded),
      ),
    );
  }

  Future<void> saveFile(String url, String fileName) async {
    emit(state.copyWith(saveStatus: LoadingStatus.loading));
    final result = await _urlRepository.downloadFile(url, fileName: fileName);
    if (!isAlive) return;
    result.fold(
      (failure) => emit(
        state.copyWith(saveStatus: LoadingStatus.error, saveFailure: failure),
      ),
      (_) => emit(state.copyWith(saveStatus: LoadingStatus.loaded)),
    );
  }

  Future<void> openUrl(String url) async {
    await _urlRepository.launchUrl(url: url);
  }
}
