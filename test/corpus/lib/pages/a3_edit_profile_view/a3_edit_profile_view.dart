import 'package:flutter/material.dart';
import '../../shared/a3/dep_465.dart';
import '../../shared/a3/dep_467.dart';
import '../../shared/a3/dep_434.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: context.l10n.editProfile,
      bottomSafeArea: false,
      body: const EditProfileBlocProvider(child: EditProfileBody()),
      appBar: CustomAppBar(
        title: context.l10n.profile,
        path: KRoute.profile,
      ),
      resizeToAvoidBottomInset: true,
      showSearch: false,
    );
  }
}
