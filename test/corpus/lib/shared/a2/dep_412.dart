import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

@injectable
class LocationPermissionsCubit extends SafeCubit<LocationPermissionsState> {
  LocationPermissionsCubit({
    required IPermissionRepository permissionRepository,
  }) : _permissionRepository = permissionRepository,
       super(
         const LocationPermissionsState(
           status: LocationPermissions.unknown,
           isLoading: false,
         ),
       );
  final IPermissionRepository _permissionRepository;

  Future<void> requestLocationPermission() async {
    emit(
      LocationPermissionsState(
        status: LocationPermissions.unknown,
        isLoading: true,
        initialStatus:
            state.initialStatus ??
            _permissionRepository.currectLocationPermission,
      ),
    );
    final result = await _permissionRepository.requestLocationPermission();

    result.fold(
      (l) => emit(
        LocationPermissionsState(
          status: LocationPermissions.unknown,
          isLoading: false,
          initialStatus: state.initialStatus,
          failure: l,
        ),
      ),
      (r) => emit(
        LocationPermissionsState(
          status: r,
          isLoading: false,
          initialStatus: state.initialStatus ?? r,
        ),
      ),
    );
  }

  Future<void> openAppSettings() async {
    await _permissionRepository.openAppSettings();
  }
}
