import 'package:flutter/material.dart';
import 'empty_stub.dart';

class AppScrollbarWidget extends StatefulWidget {
  const AppScrollbarWidget({
    required this.builder,
    super.key,
    this.axis = Axis.vertical,
    this.controller,
    this.scrollbarPadding = const EdgeInsets.symmetric(horizontal: 8),
  });

  final Axis axis;
  final ScrollController? controller;
  final Widget Function(ScrollController controller) builder;
  final EdgeInsets scrollbarPadding;

  @override
  State<AppScrollbarWidget> createState() => _AppScrollbarWidgetState();
}

class _AppScrollbarWidgetState extends State<AppScrollbarWidget> {
  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? ScrollController();
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scrollable = widget.builder(_controller);
    return RawScrollbar(
      thumbColor: mainText2,
      radius: const Radius.circular(8),
      thickness: 3,
      thumbVisibility: true,
      trackVisibility: true,
      trackColor: const Color(0xFFF1EDEA),
      trackRadius: const Radius.circular(8),
      padding: widget.scrollbarPadding,
      controller: _controller,
      scrollbarOrientation: widget.axis == Axis.horizontal
          ? ScrollbarOrientation.bottom
          : ScrollbarOrientation.right,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: scrollable,
      ),
    );
  }
}
