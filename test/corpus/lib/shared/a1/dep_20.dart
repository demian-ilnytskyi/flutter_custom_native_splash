import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'empty_stub.dart';

/// Configuration for flavor-specific area restrictions
class AreaConfig {
  static Flavor? _manualOverride;
  static Flavor? _gpsOverride;

  /// Manually overrides which resort's [AreaRestriction] is returned by
  /// [current], independent of the installed build's [FlavorConfig.currentFlavor].
  /// Pass `null` to clear the override and fall back to the build's own flavor.
  static set manualOverride(Flavor? flavor) => _manualOverride = flavor;

  /// GPS-driven override: the resort the user's current position is inside,
  /// or `null` if they are outside every known resort area. Takes priority
  /// over [itineraryOverride] and [manualOverride] whenever set. Never
  /// persisted — set by `FlutterMapManagementCubit`'s GPS listener, and only
  /// ever active on [Flavor.general] builds (resort-specific builds have one
  /// fixed resort).
  static set gpsOverride(Flavor? flavor) => _gpsOverride = flavor;

  /// Itinerary-driven override: the resort resolved from the user's active
  /// itinerary (e.g. hotel region), or `null` if there is none / it didn't
  /// match a known resort. Takes priority over [manualOverride], but yields
  /// to [gpsOverride] whenever the user is physically detected inside a
  /// resort. Never persisted — set by `ItineraryCubit` when its state
  /// changes, and only meaningful on [Flavor.general] builds.
  static Flavor? itineraryOverride;

  /// Whether the resort switcher should be locked because GPS or the active
  /// itinerary currently determines the resort, or because this is a dedicated resort build.
  static bool get isLocked =>
      !FlavorConfig.isMultiResort ||
      _gpsOverride != null ||
      itineraryOverride != null;

  /// Whether the resort switcher should be locked because GPS currently
  /// places the user inside a resort area.
  static bool get isLockedByGps => _gpsOverride != null;

  /// Clears both overrides so a stale resort lock from the previous
  /// account can't leak into the next session (e.g. across logout/login
  /// without an app restart).
  static void resetOverrides() {
    _gpsOverride = null;
    itineraryOverride = null;
  }

  /// All resorts a user can manually pick from (excludes [Flavor.general],
  /// which has no real resort data, and [Flavor.item8] which is a dedicated event build).
  static List<Flavor> get selectableResorts => Flavor.values
      .where((flavor) => flavor != Flavor.general && flavor != Flavor.item8)
      .toList();

  static String displayNameFor(Flavor flavor) =>
      'resort.names.${flavor.name}'.tr();

  /// Canonical (locale-independent) resort names used to match free-text
  /// itinerary data against a [Flavor]. Kept separate from [displayNameFor]
  /// (which is locale-dependent via `.tr()`) because the backend's region
  /// field is assumed to always use these reference names regardless of the
  /// app's active locale — mirrors the English strings in `resort.names.*`.
  static const Map<Flavor, String> _canonicalNames = {
    Flavor.item9: 'Slate ',
    Flavor.valdisere: 'Elm maple t',
    Flavor.courchevel: 'Xray elm m',
    Flavor.valthorens: 'Tango amber',
    Flavor.meribel: 'Maple t',
    Flavor.lesmenuires: 'November uni',
    Flavor.laplagne: 'Tango amb',
    Flavor.lesarcs: 'Yankee f',
    Flavor.vallandry: 'River bravo indi',
    Flavor.avoriaz: 'Quartz ',
    Flavor.morzine: 'Victor ',
    Flavor.corvara: 'Fern no',
    Flavor.serrechevalier: 'Hotel oscar vic',
    Flavor.verbier: 'Golf no',
    Flavor.lesgets: 'Echo lim',
    Flavor.chamonix: 'Quebec x',
    Flavor.item8: 'Delta kilo romeo',
  };

  static const Map<String, String> _diacriticsMap = {
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'î': 'i',
    'ï': 'i',
    'ô': 'o',
    'ö': 'o',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
  };

  static String _normalize(String value) {
    var result = value.toLowerCase();
    _diacriticsMap.forEach((accented, plain) {
      result = result.replaceAll(accented, plain);
    });
    return result;
  }

  /// Matches free-text [region] (e.g. an itinerary hotel's region field)
  /// against each selectable resort's canonical name, case/accent-insensitive,
  /// as a substring match (so "Courchevel 1850" matches "Courchevel").
  /// Returns `null` if [region] is empty/null or matches no resort.
  static Flavor? matchRegionToResort(String? region) {
    if (region == null || region.trim().isEmpty) return null;
    final normalizedRegion = _normalize(region);
    for (final flavor in selectableResorts) {
      final normalizedName = _normalize(_canonicalNames[flavor]!);
      if (normalizedRegion.contains(normalizedName)) return flavor;
    }
    return null;
  }

  /// Scans every selectable resort's actual footprint and returns the one
  /// containing [point], or `null` if the point is outside all of them.
  /// If more than one resort's footprint contains the point (overlapping
  /// data), the resort whose [AreaRestriction.targetCoordinate] is closest
  /// to [point] wins — footprint data varies in tightness/accuracy between
  /// resorts, so raw distance to each resort's known center is the more
  /// reliable signal than which resorts happen to have dedicated corners.
  static Flavor? detectResortAt(LatLng point) {
    final matches = selectableResorts
        .where((flavor) => _areaFor(flavor).containsPointInResort(point))
        .toList();
    if (matches.isEmpty) return null;
    if (matches.length == 1) return matches.first;

    const distance = Distance();
    return matches.reduce(
      (closest, candidate) => distance.as(LengthUnit.Meter, point,
                  _areaFor(candidate).targetCoordinate) <
              distance.as(
                  LengthUnit.Meter, point, _areaFor(closest).targetCoordinate)
          ? candidate
          : closest,
    );
  }

  /// The flavor currently in effect: the GPS override if set, else the
  /// itinerary override if set, else the manual override if set, else the
  /// installed build's own [FlavorConfig.currentFlavor].
  static Flavor get currentFlavor {
    if (!FlavorConfig.isMultiResort) {
      return FlavorConfig.currentFlavor;
    }
    if (_gpsOverride != null) return _gpsOverride!;
    if (itineraryOverride != null) return itineraryOverride!;
    if (_manualOverride != null) return _manualOverride!;
    return _defaultFlavor;
  }

  static Flavor get _defaultFlavor =>
      FlavorConfig.currentFlavor == Flavor.lesarcs
          ? Flavor.lesarcs
          : Flavor.courchevel;

  static AreaRestriction get current => _areaFor(currentFlavor);

  static AreaRestriction _areaFor(Flavor flavor) => switch (flavor) {
        Flavor.item9 => _item9Area,
        Flavor.valdisere => _valdisereArea,
        Flavor.courchevel => _courchevelArea,
        Flavor.valthorens => _valthorensArea,
        Flavor.meribel => _meribelArea,
        Flavor.lesmenuires => _lesmenuiresArea,
        Flavor.laplagne => _laplagneArea,
        Flavor.lesarcs => _lesarcsArea,
        Flavor.vallandry => _vallandryArea,
        Flavor.avoriaz => _avoriazArea,
        Flavor.morzine => _morzineArea,
        Flavor.corvara => _corvaraArea,
        Flavor.serrechevalier => _serrechevalierArea,
        Flavor.verbier => _verbierArea,
        Flavor.general => _generalArea,
        Flavor.lesgets => _lesgetsArea,
        Flavor.chamonix => _chamonixArea,
        Flavor.item8 => _valthorensArea,
      };

  static const _chamonixArea = AreaRestriction(
    corner1: LatLng(46.05272, 6.71639), // Northwest
    corner2: LatLng(46.05272, 6.98374), // Northeast
    corner3: LatLng(45.86428, 6.98374), // Southeast
    corner4: LatLng(45.86428, 6.71639), // Southwest
    targetCoordinate: LatLng(45.9237, 6.8694), // Chamonix centre
  );

  static const AreaRestriction _lesmenuiresArea = AreaRestriction(
    corner1: LatLng(45.45948, 6.49094), // Northwest
    corner2: LatLng(45.45948, 6.68008), // Northeast
    corner3: LatLng(45.19869, 6.68008), // Southeast
    corner4: LatLng(45.19869, 6.49094), // Southwest
    targetCoordinate: LatLng(45.3236, 6.5359), // Main lift
  );

  static const _lesgetsArea = AreaRestriction(
    corner1: LatLng(46.32323, 6.55622), // Northwest
    corner2: LatLng(46.32323, 6.88667), // Northeast
    corner3: LatLng(46.11856, 6.88667), // Southeast
    corner4: LatLng(46.11856, 6.55622), // Southwest
    targetCoordinate: LatLng(46.1590, 6.6693), // Village centre
  );

  static const _verbierArea = AreaRestriction(
    corner1: LatLng(46.20627, 7.16850), // Northwest
    corner2: LatLng(46.20627, 7.40777), // Northeast
    corner3: LatLng(46.03363, 7.40777), // Southeast
    corner4: LatLng(46.03363, 7.16850), // Southwest
    targetCoordinate: LatLng(46.0964, 7.2286), // Main lift
  );

  static const _serrechevalierArea = AreaRestriction(
    corner1: LatLng(44.98059, 6.47596), // Northwest
    corner2: LatLng(44.98059, 6.64270), // Northeast
    corner3: LatLng(44.88160, 6.64270), // Southeast
    corner4: LatLng(44.88160, 6.47596), // Southwest
    targetCoordinate: LatLng(44.9333, 6.5500), // Main lift
  );

  static const AreaRestriction _corvaraArea = AreaRestriction(
    corner1: LatLng(46.79923, 11.55066), // Northwest
    corner2: LatLng(46.79923, 12.02373), // Northeast
    corner3: LatLng(46.40780, 12.02373), // Southeast
    corner4: LatLng(46.40780, 11.55066), // Southwest
    targetCoordinate:
        LatLng(46.55195371541478, 11.874539646393538), // Main lift
  );

  static const AreaRestriction _morzineArea = AreaRestriction(
    corner1: LatLng(46.32323, 6.55622), // Northwest
    corner2: LatLng(46.32323, 6.88667), // Northeast
    corner3: LatLng(46.11856, 6.88667), // Southeast
    corner4: LatLng(46.11856, 6.55622), // Southwest
    targetCoordinate: LatLng(46.1799, 6.7093), // Main lift
  );

  static const AreaRestriction _avoriazArea = AreaRestriction(
    corner1: LatLng(46.32323, 6.55622), // Northwest
    corner2: LatLng(46.32323, 6.88667), // Northeast
    corner3: LatLng(46.11856, 6.88667), // Southeast
    corner4: LatLng(46.11856, 6.55622), // Southwest
    targetCoordinate: LatLng(46.1928, 6.7732), // Main lift
  );

  static const AreaRestriction _vallandryArea = AreaRestriction(
    corner1: LatLng(45.62317, 6.61775), // Northwest
    corner2: LatLng(45.62317, 6.88677), // Northeast
    corner3: LatLng(45.44648, 6.88677), // Southeast
    corner4: LatLng(45.44648, 6.61775), // Southwest
    targetCoordinate: LatLng(45.5836, 6.7639), // Main lift
  );

  static const AreaRestriction _meribelArea = AreaRestriction(
    corner1: LatLng(45.45948, 6.49094), // Northwest
    corner2: LatLng(45.45948, 6.68008), // Northeast
    corner3: LatLng(45.19869, 6.68008), // Southeast
    corner4: LatLng(45.19869, 6.49094), // Southwest
    targetCoordinate: LatLng(45.397528, 6.56436), // Main lift
  );

  static const AreaRestriction _courchevelArea = AreaRestriction(
    corner1: LatLng(45.45948, 6.49094), // Northwest
    corner2: LatLng(45.45948, 6.68008), // Northeast
    corner3: LatLng(45.19869, 6.68008), // Southeast
    corner4: LatLng(45.19869, 6.49094), // Southwest
    targetCoordinate: LatLng(45.4149, 6.6349), // Main lift
  );

  static const AreaRestriction _valthorensArea = AreaRestriction(
    corner1: LatLng(45.45948, 6.49094), // Northwest
    corner2: LatLng(45.45948, 6.68008), // Northeast
    corner3: LatLng(45.19869, 6.68008), // Southeast
    corner4: LatLng(45.19869, 6.49094), // Southwest
    targetCoordinate: LatLng(45.2975, 6.5807), // Main lift
  );

  static const AreaRestriction _valdisereArea = AreaRestriction(
    corner1: LatLng(45.51559, 6.85065), // Northwest
    corner2: LatLng(45.51559, 7.07923), // Northeast
    corner3: LatLng(45.40137, 7.07923), // Southeast
    corner4: LatLng(45.40137, 6.85065), // Southwest
    targetCoordinate: LatLng(45.4486, 6.9803), // Main lift
  );

  static const _item9Area = AreaRestriction(
    corner1: LatLng(45.51559, 6.85065), // Northwest
    corner2: LatLng(45.51559, 7.07923), // Northeast
    corner3: LatLng(45.40137, 7.07923), // Southeast
    corner4: LatLng(45.40137, 6.85065), // Southwest
    targetCoordinate: LatLng(45.4676, 6.9058), // Main lift
  );

  static const AreaRestriction _laplagneArea = AreaRestriction(
    corner1: LatLng(45.62317, 6.61775), // Northwest
    corner2: LatLng(45.62317, 6.88677), // Northeast
    corner3: LatLng(45.44648, 6.88677), // Southeast
    corner4: LatLng(45.44648, 6.61775), // Southwest
    targetCoordinate: LatLng(45.5081, 6.6764), // Main lift
  );

  static const AreaRestriction _lesarcsArea = AreaRestriction(
    corner1: LatLng(45.62317, 6.61775), // Northwest
    corner2: LatLng(45.62317, 6.88677), // Northeast
    corner3: LatLng(45.44648, 6.88677), // Southeast
    corner4: LatLng(45.44648, 6.61775), // Southwest
    targetCoordinate: LatLng(45.5719, 6.8281), // Main lift
  );

  static const AreaRestriction _generalArea = AreaRestriction(
    corner1: LatLng(-85.0, -180.0), // Southwest
    corner2: LatLng(-85.0, 180.0), // Southeast
    corner3: LatLng(85.0, 180.0), // Northeast
    corner4: LatLng(85.0, -180.0), // Northwest
    targetCoordinate: LatLng(47.1259, 11.6842),
  );
}

/// Represents an area restriction with corner coordinates and target
class AreaRestriction {
  const AreaRestriction({
    required this.corner1,
    required this.corner2,
    required this.corner3,
    required this.corner4,
    required this.targetCoordinate,
    this.resortCorners,
  });

  final LatLng corner1; // Southwest
  final LatLng corner2; // Southeast
  final LatLng corner3; // Northeast
  final LatLng corner4; // Northwest
  final LatLng targetCoordinate;
  final List<LatLng>? resortCorners;

  /// Get all corner coordinates as a list
  List<LatLng> get corners => [corner1, corner2, corner3, corner4];

  List<LatLng> get effectiveResortCorners => resortCorners ?? corners;

  /// Get the bounding box of the area
  LatLngBounds get bounds {
    final latitudes = corners.map((c) => c.latitude).toList();
    final longitudes = corners.map((c) => c.longitude).toList();

    final minLat = latitudes.reduce((a, b) => a < b ? a : b);
    final maxLat = latitudes.reduce((a, b) => a > b ? a : b);
    final minLng = longitudes.reduce((a, b) => a < b ? a : b);
    final maxLng = longitudes.reduce((a, b) => a > b ? a : b);

    return LatLngBounds(
      LatLng(minLat, minLng), // Southwest
      LatLng(maxLat, maxLng), // Northeast
    );
  }

  LatLngBounds get resortBounds {
    final c = effectiveResortCorners;
    final lats = c.map((e) => e.latitude).toList();
    final lngs = c.map((e) => e.longitude).toList();
    return LatLngBounds(
      LatLng(lats.reduce((a, b) => a < b ? a : b),
          lngs.reduce((a, b) => a < b ? a : b)),
      LatLng(lats.reduce((a, b) => a > b ? a : b),
          lngs.reduce((a, b) => a > b ? a : b)),
    );
  }

  /// Check if a coordinate is inside this area using point-in-polygon algorithm
  bool containsPoint(LatLng point) => _isPointInPolygon(point, corners);

  /// Check if a coordinate is inside this resort's actual footprint
  /// ([effectiveResortCorners]), as opposed to the (sometimes much larger,
  /// map-panning-only) [corners] bounds used by [containsPoint].
  bool containsPointInResort(LatLng point) =>
      _isPointInPolygon(point, effectiveResortCorners);

  /// Constrain a coordinate to stay within the area bounds
  /// If the point is outside, it will be moved to the nearest valid position
  LatLng constrainToBounds(LatLng point) {
    if (containsPoint(point)) {
      return point; // Point is already inside, no need to constrain
    }

    // If point is outside the polygon, constrain to bounding box as fallback
    final areaBounds = bounds;
    final constrainedLat = point.latitude.clamp(
      areaBounds.southWest.latitude,
      areaBounds.northEast.latitude,
    );
    final constrainedLng = point.longitude.clamp(
      areaBounds.southWest.longitude,
      areaBounds.northEast.longitude,
    );

    final constrainedPoint = LatLng(constrainedLat, constrainedLng);

    // If the constrained point is still outside (due to polygon shape),
    // find the closest point on the polygon boundary
    if (!containsPoint(constrainedPoint)) {
      return _findClosestPointOnBoundary(point);
    }

    return constrainedPoint;
  }

  /// Find the closest point on the polygon boundary to the given point
  LatLng _findClosestPointOnBoundary(LatLng point) {
    LatLng? closestPoint;
    double minDistance = double.infinity;

    // Check each edge of the polygon
    for (int i = 0; i < corners.length; i++) {
      final j = (i + 1) % corners.length;
      final edgeStart = corners[i];
      final edgeEnd = corners[j];

      final closestOnEdge =
          _closestPointOnLineSegment(point, edgeStart, edgeEnd);
      final distance =
          const Distance().as(LengthUnit.Meter, point, closestOnEdge);

      if (distance < minDistance) {
        minDistance = distance;
        closestPoint = closestOnEdge;
      }
    }

    return closestPoint ??
        targetCoordinate; // Fallback to center if no closest point found
  }

  /// Find the closest point on a line segment to the given point
  LatLng _closestPointOnLineSegment(
      LatLng point, LatLng lineStart, LatLng lineEnd) {
    final A = point.latitude - lineStart.latitude;
    final B = point.longitude - lineStart.longitude;
    final C = lineEnd.latitude - lineStart.latitude;
    final D = lineEnd.longitude - lineStart.longitude;

    final dot = A * C + B * D;
    final lenSq = C * C + D * D;

    if (lenSq == 0) {
      return lineStart; // Line segment is actually a point
    }

    final double param = dot / lenSq;

    if (param < 0) {
      return lineStart;
    } else if (param > 1) {
      return lineEnd;
    } else {
      return LatLng(
        lineStart.latitude + param * C,
        lineStart.longitude + param * D,
      );
    }
  }

  /// Calculate minimum zoom level to fit the entire area
  double getMinZoomToFitArea() {
    final distance = const Distance().as(LengthUnit.Meter, corner1, corner3);

    // Much more permissive zoom calculation - focus on usability over strict area fitting
    if (distance > 100000) return 2.0; // > 100km - huge areas
    if (distance > 50000) return 3.0; // > 50km - very large areas
    if (distance > 30000) return 4.0; // > 30km - large resort complexes
    if (distance > 20000)
      return 5.0; // > 20km - large resort areas (Espace Killy)
    if (distance > 15000) return 6.0; // > 15km - medium-large resorts
    if (distance > 10000) return 7.0; // > 10km - medium resorts
    if (distance > 5000) return 8.0; // > 5km - smaller resorts
    return 10.0; // < 5km - small areas
  }

  /// Point-in-polygon algorithm using ray casting
  bool _isPointInPolygon(LatLng point, List<LatLng> polygon) {
    int intersections = 0;

    for (int i = 0; i < polygon.length; i++) {
      final int j = (i + 1) % polygon.length;

      if (_rayIntersectsSegment(point, polygon[i], polygon[j])) {
        intersections++;
      }
    }

    return intersections % 2 == 1;
  }

  /// Check if a ray from the point to the right intersects with a line segment
  bool _rayIntersectsSegment(
      LatLng point, LatLng segmentStart, LatLng segmentEnd) {
    final px = point.longitude;
    final py = point.latitude;
    final sx = segmentStart.longitude;
    final sy = segmentStart.latitude;
    final ex = segmentEnd.longitude;
    final ey = segmentEnd.latitude;

    // Check if the ray is within the y-range of the segment
    if (sy > py == ey > py) return false;

    // Calculate the x-coordinate where the ray intersects the segment
    final intersectionX = sx + (py - sy) / (ey - sy) * (ex - sx);

    // Check if the intersection is to the right of the point
    return intersectionX > px;
  }
}
