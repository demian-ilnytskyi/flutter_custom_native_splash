// ignore_for_file: invalid_annotation_target

import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class ResortModelV2 {
  const ResortModelV2({
    required this.info,
    required this.slopes,
    required this.lifts,
    required this.webcams,
    required this.curortGroup,
  });
  final String? curortGroup;
  final CommonInfoV2 info;
  final SlopesV2 slopes;
  final LiftsV2 lifts;
  final List<VideoModel> webcams;
}

class CommonInfoV2 {
  const CommonInfoV2({
    required this.name,
    required this.country,
    required this.flagPath,
    required this.description,
    required this.allTimeStart,
    required this.allTimeEnd,
    required this.selectedTimeStart,
    required this.selectedTimeEnd,
  });
  final String name;
  final String country;
  final String flagPath;
  final String description;
  final TimeOfDay allTimeStart;
  final TimeOfDay allTimeEnd;
  final TimeOfDay selectedTimeStart;
  final TimeOfDay selectedTimeEnd;
}

class SlopesV2 {
  const SlopesV2({
    required this.altitudeFrom,
    required this.altitudeTo,
    required this.slopes,
  });
  final String altitudeFrom;
  final String altitudeTo;
  final List<SlopesModel> slopes;
}

class LiftsV2 {
  const LiftsV2({
    required this.lifts,
    required this.peoplePerHour,
    required this.liftCount,
  });
  final Map<LiftTypes, int> lifts;
  final int peoplePerHour;
  final int liftCount;
}
