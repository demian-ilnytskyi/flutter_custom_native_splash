import 'package:equatable/equatable.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

class LocalConfigCubit extends SafeCubit<LocalConfigState> {
  LocalConfigCubit() : super(const LocalConfigState()) {
    getShareLocationWithGroup();
  }

  final LocalDataSource _localDataSource = getIt<LocalDataSource>();

  void getShareLocationWithGroup() {
    final bool? isShare = _localDataSource.getIsShareLocationWithGroup();
    emit(state.copyWith(shareLocation: isShare ?? true));
  }

  Future<void> toggleShareLocation(bool value) async {
    await getIt<AnalyticsService>().locationShareToggled(enabled: value);
    emit(state.copyWith(shareLocation: value));
    await _localDataSource.setIsShareLocationWithGroup(value);
  }
}
