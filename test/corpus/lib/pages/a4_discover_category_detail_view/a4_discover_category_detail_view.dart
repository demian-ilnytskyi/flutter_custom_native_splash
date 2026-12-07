import '../../shared/a4/dep_575.dart';
import '../../shared/a4/dep_576.dart';
import '../../shared/a4/dep_530.dart';
import '../../shared/a4/dep_532.dart';
import '../../shared/a4/dep_577.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DiscoverCategoryDetailView extends StatelessWidget {
  const DiscoverCategoryDetailView({
    required this.itemId,
    required this.categoryId,
    required this.itemTitle,
    super.key,
  });

  final String itemId;
  final String categoryId;
  final String itemTitle;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: DiscoverCategoryDetaileBlocProvider(
        categoryId: categoryId,
        itemId: itemId,
        child: DiscoverCategoryDetailsPage(
          itemId: itemId,
          categoryId: categoryId,
        ),
      ),
      bottomSafeArea: false,
      appBar: CustomAppBar(
        title: itemTitle.isNotEmpty
            ? itemTitle
            : context.l10n.discoverCategoryDetailsTitle,
        onBack: () {
          if (itemId == 'Alp') {
            context.goNamed(KRoute.discover.name);
            return;
          }
          context.pop();
        },
        pathName: KRoute.discoverCategoryDetails.name,
      ),
    );
  }
}
