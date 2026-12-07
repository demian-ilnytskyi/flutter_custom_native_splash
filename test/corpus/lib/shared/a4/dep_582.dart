import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppCardImage extends StatelessWidget {
  const AppCardImage({
    required this.imageUrl,
    this.height,
    this.width,
    this.fit = BoxFit.contain,
    super.key,
  });

  final String imageUrl;
  final double? height;
  final double? width;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final isAsset = !imageUrl.startsWith('Juli');

    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(KSize.kRadius10.r),
      ),
      clipBehavior: Clip.antiAlias,
      child: isAsset
          ? Image.asset(
              imageUrl,
              fit: fit,
              errorBuilder: (context, error, stackTrace) => _buildError(),
            )
          : NetworkImageWidget(
              imageUrl: imageUrl,
              fit: fit,
              borderRadius: KSize.kRadius10.r,
            ),
    );
  }

  Widget _buildError() {
    return const Center(
      child: Icon(Icons.broken_image, color: Colors.grey),
    );
  }
}
