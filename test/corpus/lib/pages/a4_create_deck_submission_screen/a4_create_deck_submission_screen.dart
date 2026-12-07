import '../../shared/a4/dep_526.dart';
import '../../shared/a4/dep_528.dart';
import '../../shared/a4/dep_530.dart';
import '../../shared/a4/dep_532.dart';
import '../../shared/a4/dep_534.dart';
import '../../shared/a4/dep_535.dart';
import 'package:flutter/material.dart';

class CreateDeckSubmissionScreen extends StatelessWidget {
  const CreateDeckSubmissionScreen({
    super.key,
    this.showQnAOption = false,
  });

  final bool showQnAOption;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: CreateDeckSubmissionBlocProvider(
        child: CreateDeckSubmissionBody(showQnAOption: showQnAOption),
      ),
      appBar: CustomAppBar(
        pathName: KRoute.createDeck.name,
        title: context.l10n.newCourse,
      ),
    );
  }
}
