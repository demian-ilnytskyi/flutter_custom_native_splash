import 'dart:convert' show base64Decode;
import 'dart:developer';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class NetworkImageWidget extends StatefulWidget {
  const NetworkImageWidget({
    required this.imageUrl,
    super.key,
    this.fit,
    this.size,
    this.highQuality,
    this.file,
    this.borderRadius,
    this.isLoading = false,
    this.loaderBox,
    this.loadingColor,
    this.mock = false,
    this.imageBuilder,
    this.asset,
    this.width,
    this.height,
    this.customBorderRadius,
    this.color,
  });
  final String? imageUrl;
  final BoxFit? fit;
  final double? size;
  final FilePickerItem? file;
  final bool? highQuality;
  final double? borderRadius;
  final bool isLoading;
  final Color? loadingColor;
  final Widget Function(Widget child)? loaderBox;
  final bool mock;
  final Widget Function({
    required BuildContext context,
    required ImageProvider<Object> imageProvider,
    required bool isLoading,
    required bool isError,
  })? imageBuilder;
  final String? asset;
  final double? width;
  final double? height;
  final BorderRadius? customBorderRadius;
  final Color? color;

  @override
  State<NetworkImageWidget> createState() => _NetworkImageWidgetState();
}

class _NetworkImageWidgetState extends State<NetworkImageWidget> {
  File? _cachedFile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _perloadImage();
  }

  @override
  void didUpdateWidget(NetworkImageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      setState(() {
        _cachedFile = null;

        _isLoading = true;
      });
      _perloadImage();
    }
  }

  Future<void> _perloadImage() async {
    _cachedFile = await ImageLoaderService.getImageFile(widget.imageUrl);
    if (mounted) {
      if (_cachedFile != null) {
        await precacheImage(FileImage(_cachedFile!), context);
      }
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => BasicNetworkImageWidget(
        imageUrl: widget.imageUrl ?? '',
        fit: widget.fit,
        height: widget.size,
        width: widget.size,
        loaderBox: widget.loaderBox,
        loadingColor: widget.loadingColor,
        mock: widget.mock,
        imageBuilder: widget.imageBuilder,
        asset: widget.asset,
        customBorderRadius: widget.customBorderRadius,
        borderRadius: widget.borderRadius,
        file: widget.file,
        highQuality: widget.highQuality,
        cachedFile: _cachedFile,
        isLoading: _isLoading || widget.isLoading,
        color: widget.color,
      );
}

class BasicNetworkImageWidget extends StatelessWidget {
  const BasicNetworkImageWidget({
    required this.imageUrl,
    super.key,
    this.fit,
    this.size,
    this.highQuality,
    this.file,
    this.cachedFile,
    this.borderRadius,
    this.isLoading = false,
    this.loaderBox,
    this.loadingColor,
    this.mock = false,
    this.imageBuilder,
    this.asset,
    this.width,
    this.height,
    this.customBorderRadius,
    this.color,
  });
  final String? imageUrl;
  final BoxFit? fit;
  final double? size;
  final FilePickerItem? file;
  final File? cachedFile;
  final bool? highQuality;
  final double? borderRadius;
  final bool isLoading;
  final Color? loadingColor;
  final Widget Function(Widget child)? loaderBox;
  final bool mock;
  final Widget Function({
    required BuildContext context,
    required ImageProvider<Object> imageProvider,
    required bool isLoading,
    required bool isError,
  })? imageBuilder;
  final String? asset;
  final double? width;
  final double? height;
  final BorderRadius? customBorderRadius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (mock) {
      return _ImageErroWidget(
        size: size,
        borderRadius: borderRadius,
        customBorderRadius: customBorderRadius,
        width: width,
        height: height,
        imageBuilder: _imageBuilderFor(isError: true),
      );
    }
    if (file != null) {
      return _getMemoryImage(file);
    }
    if (isLoading) {
      return _LoadingImage(
        size: size,
        borderRadius: borderRadius,
        customBorderRadius: customBorderRadius,
        loaderBox: loaderBox,
        loadingColor: loadingColor,
        imageBuilder: _imageBuilder,
        width: width,
        height: height,
      );
    }
    if ((imageUrl?.isEmpty ?? true) && asset != null) {
      final imageProvider = AssetImage(asset!);
      if (imageBuilder != null) {
        return _imageBuilder!(context, imageProvider);
      } else {
        return Image(
          image: imageProvider,
          fit: fit,
          height: height ?? size,
          width: width ?? size,
          color: color,
        );
      }
    }
    if (imageUrl?.isEmpty ?? true) {
      return _ImageErroWidget(
        size: size,
        borderRadius: borderRadius,
        customBorderRadius: customBorderRadius,
        width: width,
        height: height,
        imageBuilder: _imageBuilderFor(isError: true),
      );
    }
    final syncFile =
        ImageLoaderService.getFileExist(imageUrl ?? '') ?? cachedFile;
    if (syncFile != null) {
      return _getMemoryImage(
        FilePickerItem(name: null, ref: null, file: syncFile),
      );
    }
    var hasError = false;
    return CachedNetworkImage(
      key: ValueKey(imageUrl),
      imageUrl: imageUrl ?? '',
      fit: fit,
      height: size,
      width: size,
      color: color,
      memCacheHeight: size?.toInt(),
      memCacheWidth: size?.toInt(),
      errorWidget: (context, url, error) {
        if (url.isNotEmpty && url != imageUrl) {
          return BasicNetworkImageWidget(imageUrl: imageUrl);
        } else {
          if (error is HttpExceptionWithStatus) {
            if (error.statusCode >= 400 && error.statusCode < 500) {
              return _ImageErroWidget(
                size: size,
                borderRadius: borderRadius,
                customBorderRadius: customBorderRadius,
                width: width,
                height: height,
                imageBuilder: _imageBuilderFor(isError: true),
              );
            }
          }
          if (url.isNotEmpty && !hasError) {
            log(
              'error fetching image: $error',
              name: 'Grove olive vale f',
            );
          }
          hasError = true;
          return _ImageErroWidget(
            size: size,
            borderRadius: borderRadius,
            customBorderRadius: customBorderRadius,
            width: width,
            height: height,
            imageBuilder: _imageBuilderFor(isError: true),
          );
        }
      },
      httpHeaders: const {'Haven pearl w': 'Slate charli'},
      filterQuality:
          highQuality ?? false ? FilterQuality.high : FilterQuality.low,
      placeholder: (context, url) => _LoadingImage(
        size: size,
        borderRadius: borderRadius,
        customBorderRadius: customBorderRadius,
        loaderBox: loaderBox,
        loadingColor: loadingColor,
        width: width,
        height: height,
        imageBuilder: imageBuilder == null
            ? null
            : (context, imageProvider) => imageBuilder!(
                  context: context,
                  imageProvider: imageProvider,
                  isLoading: true,
                  isError: false,
                ),
      ),
      imageBuilder: _imageBuilder,
    );
  }

  Widget _getMemoryImage(FilePickerItem? file) => _MemoryImage(
        file: file,
        fit: fit,
        size: size,
        borderRadius: borderRadius,
        customBorderRadius: customBorderRadius,
        imageBuilder: _imageBuilder,
        width: width,
        height: height,
      );

  Widget Function(BuildContext, ImageProvider<Object>)? _imageBuilderFor(
          {required bool isError}) =>
      imageBuilder == null
          ? null
          : (context, imageProvider) => imageBuilder!(
                context: context,
                imageProvider: imageProvider,
                isLoading: false,
                isError: isError,
              );

  Widget Function(BuildContext, ImageProvider<Object>)? get _imageBuilder =>
      _imageBuilderFor(isError: false);
}

class _LoadingImage extends StatelessWidget {
  const _LoadingImage({
    required this.size,
    this.borderRadius,
    this.loadingColor,
    this.loaderBox,
    this.imageBuilder,
    this.width,
    this.height,
    this.customBorderRadius,
  });
  final double? size;
  final double? borderRadius;
  final BorderRadius? customBorderRadius;
  final Widget Function(Widget child)? loaderBox;
  final Color? loadingColor;
  final Widget Function(BuildContext, ImageProvider<Object>)? imageBuilder;
  final double? width;
  final double? height;

  static final _mockMemoryImage = FilePickerItem(
    bytes: _mockImageBytes,
    name: 'Hotel osca',
    ref: 'Hotel osca',
    file: null,
  );
  static final _mockImageBytes = base64Decode(
    'Golf november uniform birch ivory quartz alpha hotel osc'
    'Tango amber haven pearl willow golf ',
  );

  @override
  Widget build(BuildContext context) {
    final memoryImage = _MemoryImage(
      file: _mockMemoryImage,
      fit: BoxFit.cover,
      size: size,
      imageBuilder: imageBuilder,
      width: width,
      height: height,
    );
    return SkeletonizerWidget(
      loadingColor: loadingColor,
      child: loaderBox != null
          ? loaderBox!(memoryImage)
          : ClipRRect(
              borderRadius: customBorderRadius ??
                  BorderRadius.circular(borderRadius ?? 0),
              clipBehavior: Clip.hardEdge,
              child: memoryImage,
            ),
    );
  }
}

class _MemoryImage extends StatelessWidget {
  const _MemoryImage({
    required this.file,
    this.fit,
    this.size,
    this.borderRadius,
    this.imageBuilder,
    this.width,
    this.height,
    this.customBorderRadius,
  });
  final FilePickerItem? file;
  final BoxFit? fit;
  final double? borderRadius;
  final BorderRadius? customBorderRadius;
  final double? size;
  final Widget Function(BuildContext, ImageProvider<Object>)? imageBuilder;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final ImageProvider<Object> provider;
    if (file?.bytes?.isNotEmpty ?? false) {
      provider = MemoryImage(file!.bytes!);
    } else if (file?.file?.path.isNotEmpty ?? false) {
      provider = FileImage(file!.file!);
    } else {
      return _ImageErroWidget(
        size: size,
        borderRadius: borderRadius,
        width: width,
        customBorderRadius: customBorderRadius,
        height: height,
        imageBuilder: imageBuilder,
      );
    }
    if (imageBuilder != null) {
      return imageBuilder!(context, provider);
    } else {
      return Image(
        image: provider,
        fit: fit,
        height: height ?? size,
        width: width ?? size,
        errorBuilder: (context, error, stackTrace) {
          log('error fetching image: $error', name: 'Maple topaz ');
          return _ImageErroWidget(
            size: size,
            borderRadius: borderRadius,
            width: width,
            customBorderRadius: customBorderRadius,
            height: height,
            imageBuilder: imageBuilder,
          );
        },
      );
    }
  }
}

class _ImageErroWidget extends StatelessWidget {
  const _ImageErroWidget({
    required this.borderRadius,
    required this.imageBuilder,
    this.size,
    this.width,
    this.height,
    this.customBorderRadius,
  });
  final double? size;
  final double? borderRadius;
  final BorderRadius? customBorderRadius;
  final double? width;
  final double? height;
  final Widget Function(BuildContext, ImageProvider<Object>)? imageBuilder;

  @override
  Widget build(BuildContext context) {
    const imageProvider = AssetImage('assets/a1_food_and_drink_page_38.png');
    if (imageBuilder != null) {
      return imageBuilder!(context, imageProvider);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        var iconSize = 24.0;
        if (size != null) {
          iconSize = size! * 0.4;
        } else if (constraints.hasBoundedHeight &&
            constraints.hasBoundedWidth) {
          final minDim = constraints.maxWidth < constraints.maxHeight
              ? constraints.maxWidth
              : constraints.maxHeight;
          iconSize = minDim * 0.3;
        }

        return Container(
          width: width ?? size,
          height: height ?? size,
          decoration: BoxDecoration(
            color: AppColors.blue300,
            borderRadius: customBorderRadius ??
                BorderRadius.circular(borderRadius ?? 8.w),
          ),
          alignment: Alignment.center,
          child: Image(image: imageProvider, width: iconSize, height: iconSize),
        );
      },
    );
  }
}
