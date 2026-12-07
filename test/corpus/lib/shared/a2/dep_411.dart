import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'dep_280.dart';
import 'dep_412.dart';

class LocationPermissionsBlocProvider extends StatelessWidget {
  const LocationPermissionsBlocProvider({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I.get<LocationPermissionsCubit>(),
      child: child,
    );
  }
}
