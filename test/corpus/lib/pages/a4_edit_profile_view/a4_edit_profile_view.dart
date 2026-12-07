import '../../shared/a4/dep_624.dart';
import '../../shared/a4/dep_626.dart';
import '../../shared/a4/dep_525.dart';
import 'package:flutter/material.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      resizeToAvoidBottomInset: true,
      body: const EditProfileBlocProvider(child: EditProfileBody()),
      appBar: CustomAppBar(
        pathName: KRoute.profile.name,
        title: context.l10n.profile,
      ),
    );
  }
}
