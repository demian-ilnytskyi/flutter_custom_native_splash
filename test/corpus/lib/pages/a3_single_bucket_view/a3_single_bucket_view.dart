import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../shared/a3/dep_515.dart';
import '../../shared/a3/dep_519.dart';
import '../../shared/a3/dep_520.dart';
import '../../shared/a3/dep_434.dart';
import 'package:go_router/go_router.dart';

class SingleBucketScreen extends StatelessWidget {
  const SingleBucketScreen({
    required this.id,
    this.bucketTitle,
    this.homeBucket,
    this.fallbackBucket,
    super.key,
  });

  final int id;
  final String? bucketTitle;
  final HomeBucketModel? homeBucket;
  final BucketModel? fallbackBucket;

  @override
  Widget build(BuildContext context) {
    return SingleBucketBlocProvider(
      id: id,
      child: BlocBuilder<SingleBucketBloc, SingleBucketState>(
        builder: (context, state) {
          final bucket = state.bucket;
          final resolvedTitle = (homeBucket?.title?.trim().isNotEmpty ?? false)
              ? homeBucket!.title!
              : ((bucketTitle?.trim().isNotEmpty ?? false)
                  ? bucketTitle!
                  : (bucket?.title ?? context.l10n.bucket));
          return AppScaffold(
            showSearch: false,
            bottomSafeArea: false,
            body: SingleBucketBody(
              title: resolvedTitle,
              onBack: () => context.pop(),
              fallbackBucketColor: homeBucket?.bucketColorValue ??
                  fallbackBucket?.backgroundColor.color,
              fallbackBucketIconUrl:
                  homeBucket?.bucketIconUrlValue ?? fallbackBucket?.iconUrl,
            ),
          );
        },
      ),
    );
  }
}
