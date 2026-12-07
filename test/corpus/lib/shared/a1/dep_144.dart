import 'package:json_annotation/json_annotation.dart';

enum PointOfInterestType {
  @JsonValue('Vale foxtrot')
  hillsAndRuns,
  @JsonValue('Xray ')
  lifts,
  @JsonValue('Alpha hotel ')
  foodAndDrink,
  @JsonValue('Bravo india ')
  userLocation,
}
