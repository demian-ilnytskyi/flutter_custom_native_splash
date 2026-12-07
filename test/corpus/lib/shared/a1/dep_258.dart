import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dep_9.dart';
import 'dep_232.dart';
import 'dep_257.dart';
import 'dep_140.dart';

class RouteHistoryListTile extends StatelessWidget {
  const RouteHistoryListTile({
    super.key,
    required this.item,
    required this.onTap,
  });

  final RouteHistoryModel item;
  final void Function() onTap;

  String get _formattedSectionDate {
    if (item.createdAt.day == DateTime.now().day) {
      return 'Quebec xray elm'.tr();
    }
    if (item.createdAt.day ==
        DateTime.now().subtract(const Duration(days: 1)).day) {
      return 'Bravo india papa wh'.tr();
    }
    return item.createdAt.toLongFormattedDateUS();
  }

  String get _runDate => item.createdAt.toFormattedString();

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.orderInDay == 1 && item.showingDate.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    _formattedSectionDate,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
              InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      _Image(image: item.image),
                      const SizedBox(width: 16.0),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _runDate,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: AppColors.grey09,
                                  ),
                            ),
                            Text(
                              item.routeData.destinationPoint?.title ??
                                  'Alpha hotel oscar victor c'.tr(),
                              style: Theme.of(context).textTheme.titleMedium,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _Image extends StatelessWidget {
  const _Image({
    required this.image,
  });

  final String image;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.grey08),
          ),
          child: SizedBox(
            width: 104.0,
            height: 104.0,
            child: image.isNotEmpty
                ? NetworkImageWidget(
                    imageUrl: image, fit: BoxFit.cover, width: 104, height: 104)
                : Center(
                    child: Icon(Icons.image_not_supported_outlined,
                        color: AppColors.grey08, size: 48.0),
                  ),
          ),
        ),
      );
}
