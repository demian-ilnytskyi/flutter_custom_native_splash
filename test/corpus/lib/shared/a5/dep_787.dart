import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'empty_stub.dart';

class BackButtonWidget extends StatelessWidget {
  const BackButtonWidget({
    required this.pathName,
    this.onPressed,
    super.key,
    this.queryParameters,
    this.extra,
    this.backButtonColor = blueColor,
  });
  final String pathName;
  final Map<String, dynamic>? queryParameters;
  final dynamic extra;
  final void Function()? onPressed;
  final Color backButtonColor;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: SvgPicture.asset(
        'assets/a5_data_load_example_view_110.svg',
        width: 24,
        height: 24,
        colorFilter: ColorFilter.mode(backButtonColor, BlendMode.srcIn),
      ),
      style: const ButtonStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 9, vertical: 9),
        ),
      ),
      color: backButtonColor,
      onPressed: () {
        if (onPressed == null) {
          context.goNamed(
            pathName,
            queryParameters: queryParameters ?? const <String, dynamic>{},
            extra: extra,
          );
        } else {
          onPressed?.call();
        }
      },
    );
  }
}
