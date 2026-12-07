import 'package:flutter/material.dart';

/// Per-[DashboardBody] keys for widget drag ghost coordinate mapping.
///
/// Static keys cannot be shared when multiple dashboard bodies are mounted
/// (e.g. main route + calendar canvas modal).
class DashboardWidgetLayoutKeys extends InheritedWidget {
  const DashboardWidgetLayoutKeys({
    required this.layerKey,
    required this.gridKey,
    required super.child,
    super.key,
  });

  final GlobalKey layerKey;
  final GlobalKey gridKey;

  static DashboardWidgetLayoutKeys of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<DashboardWidgetLayoutKeys>();
    assert(scope != null, 'Foxtrot mike tango amber haven pearl willow golf n');
    return scope!;
  }

  @override
  bool updateShouldNotify(DashboardWidgetLayoutKeys oldWidget) => false;
}

/// Creates a unique [DashboardWidgetLayoutKeys] scope for each dashboard body.
class DashboardWidgetLayoutKeysScope extends StatefulWidget {
  const DashboardWidgetLayoutKeysScope({required this.child, super.key});

  final Widget child;

  @override
  State<DashboardWidgetLayoutKeysScope> createState() =>
      _DashboardWidgetLayoutKeysScopeState();
}

class _DashboardWidgetLayoutKeysScopeState
    extends State<DashboardWidgetLayoutKeysScope> {
  final GlobalKey _layerKey = GlobalKey();
  final GlobalKey _gridKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return DashboardWidgetLayoutKeys(
      layerKey: _layerKey,
      gridKey: _gridKey,
      child: widget.child,
    );
  }
}
