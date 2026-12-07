import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class AvatarWidget extends StatelessWidget {
  const AvatarWidget({
    required this.image,
    required this.size,
    required this.isPaid,
    super.key,
    this.child,
    this.profileStatus,
    this.onlinePadding,
    this.isLoading = false,
    this.emptyBackgroundColor,
  });
  final ImageFromFile? image;
  final double size;
  final Widget? child;
  final ProfileStatus? profileStatus;
  final EdgeInsets? onlinePadding;
  final bool isLoading;
  final bool isPaid;
  final Color? emptyBackgroundColor;

  @override
  Widget build(BuildContext context) {
    return NetworkImageWidget(
      imageUrl: image?.url,
      file: image?.file,
      size: size,
      isLoading: isLoading,
      asset: 'assets/a2_chat_messages_screen_73.png',
      borderRadius: size / 2,
      imageBuilder:
          ({
            required BuildContext context,
            required ImageProvider<Object> imageProvider,
            required bool isLoading,
          }) {
            final loading =
                isLoading || this.isLoading || (image?.mock ?? false);
            return DecoratedBox(
              decoration: BoxDecoration(
                border: isPaid
                    ? Border.all(
                        width: 4.w,
                        color: loading
                            ? sortBorder
                            : (profileStatus.color ?? Colors.transparent),
                      )
                    : null,
                color: emptyBackgroundColor ?? grayLight,
                shape: BoxShape.circle,
                image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
              ),
              child: SizedBox(
                width: size,
                height: size,
                child: loading ? null : child,
              ),
            );
          },
    );
  }
}
