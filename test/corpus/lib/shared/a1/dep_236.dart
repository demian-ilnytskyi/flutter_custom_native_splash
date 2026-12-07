import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_9.dart';
import 'dep_140.dart';

class RouteDetailBackgroundView extends StatelessWidget {
  const RouteDetailBackgroundView({
    super.key,
    required this.successfulLoad,
    required this.imageUrl,
    this.imageBytes,
  });

  final String imageUrl;
  final bool successfulLoad;
  final Uint8List? imageBytes;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: ScreenUtil().screenWidth / 3 * 2,
        child: successfulLoad
            ? imageUrl.isNotEmpty || imageBytes != null
                ? Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      ClipRRect(
                        borderRadius:
                            const BorderRadius.all(Radius.circular(16.0)),
                        child: SizedBox(
                          width: double.infinity,
                          child: imageBytes != null
                              ? Image(
                                  image: MemoryImage(imageBytes!),
                                  fit: BoxFit.cover)
                              : NetworkImageWidget(
                                  imageUrl: imageUrl,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  imageBuilder: ({
                                    required context,
                                    required imageProvider,
                                    required isLoading,
                                    required isError,
                                  }) =>
                                      Image(
                                          image: imageProvider,
                                          fit: BoxFit.cover),
                                ),
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        height: (ScreenUtil().screenWidth / 3 * 2) / 1.5,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.grey05.withValues(alpha: 0.0),
                              AppColors.grey05.withValues(alpha: 1.0),
                            ],
                            stops: const [0.0, 0.7],
                          ),
                        ),
                      ),
                    ],
                  )
                : Center(
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: AppColors.grey08,
                      size: 48.0,
                    ),
                  )
            : null,
      );
}
