import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class DrawingToolsBloc extends SafeBloc<DrawingToolsEvent, DrawingToolsState> {
  DrawingToolsBloc() : super(const DrawingToolsState()) {
    on<_SelectTool>(_onSelectTool);
    on<_ClearTool>(_onClearTool);
  }

  void _onSelectTool(_SelectTool event, Emitter<DrawingToolsState> emit) {
    if (state.selectedTool == event.tool) {
      emit(state.copyWith(selectedTool: DrawingTool.none));
    } else {
      emit(state.copyWith(selectedTool: event.tool));
    }
  }

  void _onClearTool(_ClearTool event, Emitter<DrawingToolsState> emit) {
    if (state.selectedTool == DrawingTool.none) return;
    emit(state.copyWith(selectedTool: DrawingTool.none));
  }
}
