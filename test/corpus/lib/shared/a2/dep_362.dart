import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'dep_280.dart';
import 'dep_363.dart';
import 'dep_364.dart';
import 'dep_365.dart';
import 'dep_366.dart';

class EventsBlocProvider extends StatelessWidget {
  const EventsBlocProvider({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          lazy: false,
          create: (context) => GetIt.I.get<SentEventsBloc>(),
        ),
        BlocProvider(create: (context) => GetIt.I.get<ReceivedEventsBloc>()),
        BlocProvider(create: (context) => GetIt.I.get<CreatedEventsBloc>()),
        BlocProvider(
          lazy: false,
          create: (context) => GetIt.I.get<EventCountsBloc>(),
        ),
        BlocProvider(lazy: false, create: (context) => GetIt.I.get<UrlCubit>()),
      ],
      child: child,
    );
  }
}
