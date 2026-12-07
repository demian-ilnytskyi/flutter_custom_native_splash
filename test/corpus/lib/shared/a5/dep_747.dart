import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class SheetActionDialogCubit extends SafeCubit<SheetActionDialogState> {
  SheetActionDialogCubit() : super(const SheetActionDialogState());

  static const maxNameLength = 30;

  void initializeNameInput(String initialValue) {
    emit(_nameStateFor(initialValue));
  }

  void updateName(String value) {
    final next = _nameStateFor(value);
    if (next != state) {
      emit(next);
    }
  }

  void initializeMoveFolder() {
    emit(const SheetActionDialogState());
  }

  void selectFolder(String folderId) {
    if (folderId != state.selectedFolderId) {
      emit(state.copyWith(selectedFolderId: folderId));
    }
  }

  SheetActionDialogState _nameStateFor(String value) {
    final trimmed = value.trim();
    final isTooLong = value.length > maxNameLength;
    return SheetActionDialogState(
      isNameValid: trimmed.isNotEmpty && !isTooLong,
      isNameTooLong: isTooLong,
    );
  }
}
