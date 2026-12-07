import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class WidgetsSidebarCubit extends SafeCubit<WidgetsSidebarState> {
  WidgetsSidebarCubit() : super(const WidgetsSidebarState());

  void togglePanel() =>
      emit(state.copyWith(isPanelVisible: !state.isPanelVisible));

  void openSelection() => emit(state.copyWith(isSelectionOpen: true));

  void dismissSelection() => emit(state.copyWith(isSelectionOpen: false));

  void enterCustomize() => emit(state.copyWith(isCustomizing: true));

  void exitCustomize() =>
      emit(state.copyWith(isCustomizing: false, isSelectionOpen: false));
}
