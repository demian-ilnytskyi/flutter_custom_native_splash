import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'dep_284.dart';
import 'dep_340.dart';
import 'dep_341.dart';
import 'dep_332.dart';

class CreateEventBlocProvider extends StatelessWidget {
  const CreateEventBlocProvider({
    required this.child,
    this.eventId,
    this.event,
    super.key,
  });
  final Widget child;
  final int? eventId;
  final EventModel? event;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              GetIt.I.get<CreateEventBloc>(param1: eventId)
                ..add(CreateEventEvent.started(eventId: eventId, event: event)),
        ),
        BlocProvider(
          create: (context) {
            final bloc = GetIt.I.get<LocationAutocompleteBloc>();
            if (eventId == null) {
              bloc.add(const LocationAutocompleteEvent.search(''));
            }
            return bloc;
          },
        ),
      ],
      child: child,
    );
  }
}
