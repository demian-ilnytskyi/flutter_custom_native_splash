import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:formz/formz.dart';
import '../../shared/a1/dep_43.dart';
import '../../shared/a1/dep_44.dart';
import '../../shared/a1/dep_113.dart';
import '../../shared/a1/dep_120.dart';
import '../../shared/a1/dep_51.dart';
import '../../shared/a1/dep_95.dart';
import '../../shared/a1/dep_20.dart';
import '../../shared/a1/dep_122.dart';
import '../../shared/a1/dep_6.dart';
import '../../shared/a1/dep_121.dart';
import '../../shared/a1/dep_123.dart';
import '../../shared/a1/dep_133.dart';

class FlutterMapPage extends StatelessWidget {
  const FlutterMapPage({super.key, required this.mainScaffoldKey});

  final GlobalKey<ScaffoldState> mainScaffoldKey;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => HomeNavigationCubit()),
          BlocProvider.value(value: getIt<UserDetailsCubit>()),
          BlocProvider(create: (_) => getIt<IndustryPageCubit>()),
        ],
        child: _MapPageManagementLayer(mainScaffoldKey: mainScaffoldKey),
      );
}

class _MapPageManagementLayer extends StatefulWidget {
  /// Management Stateful Widget. Its init state handles the animation controller, initial permissions check and
  /// Firestore data initialization.
  const _MapPageManagementLayer({
    required this.mainScaffoldKey,
  });

  final GlobalKey<ScaffoldState> mainScaffoldKey;

  @override
  State<_MapPageManagementLayer> createState() =>
      __MapPageManagementLayerState();
}

class __MapPageManagementLayerState extends State<_MapPageManagementLayer>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final GlobalKey _mapPaintKey = GlobalKey();
  late TabController _homeTabController;
  late List<HomeNavigationEnum> _visibleTabs;
  bool? _cachedHasAdminAccess;
  bool? _cachedHasIndustryData;

  AnimatedMapController? _animatedMapController;
  bool _hideOutOfAreaPopup = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    final hasAdminAccess =
        context.read<NotificationAdminAppsCubit>().state.hasAdminAccess;
    final hasIndustryData = context.read<IndustryPageCubit>().state.isNotEmpty;
    _cachedHasAdminAccess = hasAdminAccess;
    _cachedHasIndustryData = hasIndustryData;
    _visibleTabs = HomeNavigationEnum.visibleTabs(
        hasAdminAccess: hasAdminAccess, hasIndustryData: hasIndustryData);
    _homeTabController = TabController(length: _visibleTabs.length, vsync: this)
      ..addListener(homeTabListener);

    final gpsInitStatus = getIt<GpsPositionCubit>().state.initStatus;
    if (gpsInitStatus.isInitial) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        getIt<GpsPositionCubit>().initData(context);
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final mapCubit = context.read<FlutterMapManagementCubit>();
      if (mapCubit.state.mapController == null) {
        await mapCubit.ensureMapInitialized();
      }

      if (mapCubit.state.mapController != null &&
          _animatedMapController == null) {
        _createAnimatedMapControllerSync(mapCubit.state);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.resumed) {
      final gpsInitStatus = getIt<GpsPositionCubit>().state.initStatus;

      if (gpsInitStatus.isInitial || gpsInitStatus.isFailure) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          getIt<GpsPositionCubit>().initData(context);
        });
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _animatedMapController?.dispose();
    _homeTabController
      ..removeListener(homeTabListener)
      ..dispose();
    super.dispose();
  }

  void homeTabListener() {
    if (_homeTabController.index < _visibleTabs.length) {
      final tab = _visibleTabs.elementAt(_homeTabController.index);
      context.read<HomeNavigationCubit>().onSet(tab);
    }
  }

  void _updateTabs(
      {required bool hasAdminAccess, required bool hasIndustryData}) {
    if (_cachedHasAdminAccess == hasAdminAccess &&
        _cachedHasIndustryData == hasIndustryData) return;
    _cachedHasAdminAccess = hasAdminAccess;
    _cachedHasIndustryData = hasIndustryData;
    final newTabs = HomeNavigationEnum.visibleTabs(
      hasAdminAccess: hasAdminAccess,
      hasIndustryData: hasIndustryData,
    );
    final currentNav = context.read<HomeNavigationCubit>().state;
    final targetIndex = newTabs.indexOf(currentNav);
    _visibleTabs = newTabs;

    _homeTabController
      ..removeListener(homeTabListener)
      ..dispose();

    _homeTabController = TabController(
      length: _visibleTabs.length,
      vsync: this,
      initialIndex: (targetIndex >= 0 ? targetIndex : _homeTabController.index)
          .clamp(0, _visibleTabs.length - 1),
    )..addListener(homeTabListener);

    if (!_visibleTabs.contains(currentNav)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            !_visibleTabs.contains(context.read<HomeNavigationCubit>().state)) {
          context.read<HomeNavigationCubit>().onSet(HomeNavigationEnum.map);
        }
      });
    }
  }

  void _createAnimatedMapControllerSync(FlutterMapManagementState state) {
    _animatedMapController =
        AnimatedMapController(vsync: this, mapController: state.mapController);
    getIt<GpsPositionCubit>().animatedMapController = _animatedMapController!;
    setState(() {});

    if (state.userLocationCoords != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final currentZoom = _animatedMapController!.mapController.camera.zoom;
        final zoomToUse = currentZoom > FlutterMapConfig.minZoom
            ? currentZoom
            : FlutterMapConfig.initialZoom;
        await _animatedMapController!.animateTo(
          dest: state.isUserInsideArea
              ? state.userLocationCoords
              : AreaConfig.current.targetCoordinate,
          zoom: zoomToUse,
          rotation: 0.0,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) => MapListenerHost(
        animatedMapController: _animatedMapController,
        visibleTabs: _visibleTabs,
        onTabsUpdate: ({required hasAdminAccess, required hasIndustryData}) {
          setState(() {
            _updateTabs(
                hasAdminAccess: hasAdminAccess,
                hasIndustryData: hasIndustryData);
          });
        },
        onAnimateToTab: (targetIndex) {
          if (_homeTabController.index != targetIndex &&
              !_homeTabController.indexIsChanging) {
            _homeTabController.animateTo(targetIndex);
          }
        },
        onMapControllerCreated: _createAnimatedMapControllerSync,
        child: MapLayerStack(
          animatedMapController: _animatedMapController,
          mapPaintKey: _mapPaintKey,
          homeTabController: _homeTabController,
          visibleTabs: _visibleTabs,
          hideOutOfAreaPopup: _hideOutOfAreaPopup,
          onDismissOutOfAreaPopup: () =>
              setState(() => _hideOutOfAreaPopup = true),
          onAddEmptyRoute: () {
            context.read<FlutterMapManagementCubit>().addEmptyRoute();
            _homeTabController.animateTo(0);
          },
        ),
      );
}
