import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class CreateEventBlocListener extends StatelessWidget {
  const CreateEventBlocListener({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // Fires once only when LocationAutocompleteBloc finishes fetching the
        // place detail (success). Previously `place.value.isEmpty` caused this
        // to fire on every intermediate status transition (3×).
        BlocListener<LocationAutocompleteBloc, LocationAutocompleteState>(
          listenWhen: (previous, current) =>
              previous.selectionStatus != current.selectionStatus,
          listener: (context, state) {
            if (state.selectionStatus == LocationAutocompleteEnum.success) {
              context.read<CreateEventBloc>().add(
                    CreateEventEvent.submit(
                      place: state.itemDetail,
                      fromCitySelection: true,
                    ),
                  );
            }
          },
        ),
        BlocListener<CreateEventBloc, CreateEventState>(
          listenWhen: (previous, current) =>
              previous.loadingStatus != current.loadingStatus,
          listener: (context, state) {
            if (state.loadingStatus == LoadingStatus.loaded) {
              final place = getPlaceName(state.initEvent?.place);
              context.read<LocationAutocompleteBloc>().add(
                    LocationAutocompleteEvent.search(place ?? '',
                        isInitial: true),
                  );
            }
          },
        ),
        BlocListener<CreateEventBloc, CreateEventState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) {
            if (state.status == CreateEventStatus.valid) {
              final locationBloc = context.read<LocationAutocompleteBloc>();
              if (locationBloc.state.place.value.isEmpty) {
                // No location entered — submit directly once without getDetail.
                // Previously this path fell through to getDetail(), which then
                // fired submit on every intermediate transition (3×).
                context.read<CreateEventBloc>().add(
                      const CreateEventEvent.submit(fromCitySelection: true),
                    );
              } else {
                locationBloc.add(const LocationAutocompleteEvent.getDetail());
              }
            }
          },
        ),
      ],
      child: child,
    );
  }

  static String? getPlaceName(String? place) {
    if (place?.isEmpty ?? true) return null;
    final parts = place!.split(', ');
    final searchPlace = parts.length > 1 ? parts.take(2).join(', ') : place;
    return searchPlace;
  }
}
