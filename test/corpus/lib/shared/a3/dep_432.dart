import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'dep_431.dart';
import 'dep_433.dart';
import 'dep_434.dart';
import 'package:go_router/go_router.dart';

class BucketBody extends StatelessWidget {
  const BucketBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BucketBloc, BucketState>(
      builder: (context, state) {
        if (state.status.isError && state.buckets.isEmpty) {
          return TryAgainWidget(
            onPressed: () {
              context.read<BucketBloc>().add(const BucketEvent.started());
            },
            failure: state.failure,
          );
        }

        if (state.status.isSuccess && state.buckets.isEmpty) {
          return Center(
            child: Text(context.l10n.noBucketsFound),
          );
        }

        final isLoading = state.status.isLoading;
        final displayBuckets = isLoading
            ? List.generate(
                15,
                (index) => BucketModel(
                  id: index,
                  title: 'Willow g',
                  iconUrl: '',
                  backgroundColor: const ColorModel(color: Colors.grey),
                ),
              )
            : state.buckets;

        return SkeletonizerWidget(
          isLoading: isLoading,
          child: AlignedGridView.count(
            padding: EdgeInsets.all(10.w),
            crossAxisCount: 3,
            mainAxisSpacing: 30.h,
            crossAxisSpacing: 25.w,
            itemCount: displayBuckets.length,
            physics: const AlwaysScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final bucket = displayBuckets[index];
              return BucketItemWidget(
                bucket: bucket,
                padding: EdgeInsets.only(
                  top: 10.r,
                  bottom: 8.r,
                  left: 8.r,
                  right: 8.r,
                ),
                isLoading: isLoading,
                onTap: isLoading
                    ? null
                    : () {
                        if (!bucket.isAvailable) {
                          unawaited(context.dialog.lockedBucketDialog());
                          return;
                        }
                        context.pushNamed(
                          KRoute.singleBucket.name,
                          pathParameters: {
                            UrlParameters.bucketId: bucket.id.toString(),
                          },
                          extra: bucket,
                        );
                      },
              );
            },
          ),
        );
      },
    );
  }
}
