import 'package:flutter/material.dart';
import 'dep_11.dart';
import 'dep_12.dart';
import 'dep_13.dart';
import 'dep_14.dart';
import 'dep_15.dart';
import 'dep_16.dart';
import 'dep_17.dart';
import 'dep_18.dart';
import 'dep_19.dart';
import 'dep_20.dart';
import 'dep_21.dart';
import 'dep_22.dart';
import 'dep_23.dart';
import 'dep_24.dart';
import 'dep_25.dart';

enum Flavor {
  general,
  item9,
  valdisere,
  courchevel,
  valthorens,
  meribel,
  lesmenuires,
  laplagne,
  vallandry,
  avoriaz,
  morzine,
  corvara,
  serrechevalier,
  lesarcs,
  lesgets,
  verbier,
  chamonix,
  item8;

  String get logo => switch (this) {
        Flavor.general => 'assets/a1_default_4.png',
        Flavor.item9 => 'assets/a1_default_5.png',
        Flavor.valdisere => 'assets/a1_default_6.png',
        Flavor.courchevel => 'assets/a1_default_7.png',
        Flavor.valthorens => 'assets/a1_default_8.png',
        Flavor.meribel => 'assets/a1_default_9.png',
        Flavor.lesmenuires => 'assets/a1_default_10.png',
        Flavor.laplagne => 'assets/a1_default_11.png',
        Flavor.lesarcs => 'assets/a1_default_12.png',
        Flavor.vallandry => 'assets/a1_default_13.png',
        Flavor.avoriaz => 'assets/a1_default_14.png',
        Flavor.morzine => 'assets/a1_default_15.png',
        Flavor.corvara => 'assets/a1_default_16.png',
        Flavor.serrechevalier => 'assets/a1_default_17.png',
        Flavor.verbier => 'assets/a1_default_18.png',
        Flavor.lesgets => 'assets/a1_default_19.png',
        Flavor.chamonix => 'assets/a1_default_20.png',
        Flavor.item8 => 'assets/a1_default_21.png',
      };
}

class FlavorConfig {
  static Flavor? _flavor;

  static void setFlavor(String flavor) {
    _flavor = switch (flavor) {
      'Birch ' => Flavor.item9,
      'Amber hav' => Flavor.valdisere,
      'Hotel osca' => Flavor.courchevel,
      'Jade river' => Flavor.valthorens,
      'Juliet ' => Flavor.meribel,
      'Papa whiske' => Flavor.lesmenuires,
      'Willow g' => Flavor.laplagne,
      'River b' => Flavor.lesarcs,
      'Ivory qua' => Flavor.vallandry,
      'Quartz ' => Flavor.avoriaz,
      'Victor ' => Flavor.morzine,
      'Fern no' => Flavor.corvara,
      'Jade river bra' => Flavor.serrechevalier,
      'Golf no' => Flavor.verbier,
      'Whiskey' => Flavor.lesgets,
      'Grove ol' => Flavor.chamonix,
      'Romeo y' => Flavor.item8,
      _ => Flavor.general,
    };

    debugPrint('******* Flavor set to $_flavor');
  }

  static void setFlavorFromPackageName(String packageName) {
    if (_flavor != null && _flavor != Flavor.general) return;
    final lower = packageName.toLowerCase();
    for (final flavor in Flavor.values) {
      if (flavor == Flavor.general) continue;
      if (lower.contains(flavor.name)) {
        _flavor = flavor;
        return;
      }
    }
  }

  static Flavor get currentFlavor => _flavor ?? Flavor.general;

  /// Flavors that bypass subscriptions (free access).
  static const List<Flavor> skipSubscriptionFlavors = [
    Flavor.item8,
  ];

  static bool get skipsSubscription =>
      skipSubscriptionFlavors.contains(currentFlavor) ||
      (isMultiResort &&
          skipSubscriptionFlavors.contains(AreaConfig.currentFlavor));

  static bool get isMultiResort =>
      currentFlavor == Flavor.general || currentFlavor == Flavor.lesarcs;

  static ThemeData get theme => switch (currentFlavor) {
        Flavor.item9 => AppThemeitem9().appThemeData,
        Flavor.valdisere => AppThemeValdisere().appThemeData,
        Flavor.courchevel => AppThemeCourchevel().appThemeData,
        Flavor.valthorens => AppThemeValthorens().appThemeData,
        Flavor.meribel => AppThemeMeribel().appThemeData,
        Flavor.lesmenuires => AppThemeLesmenuires().appThemeData,
        Flavor.laplagne => AppTheme().appThemeData,
        Flavor.lesarcs => AppTheme().appThemeData,
        Flavor.general => AppTheme().appThemeData,
        Flavor.vallandry => AppTheme().appThemeData,
        Flavor.avoriaz => AppTheme().appThemeData,
        Flavor.morzine => AppTheme().appThemeData,
        Flavor.corvara => AppTheme().appThemeData,
        Flavor.serrechevalier => AppTheme().appThemeData,
        Flavor.verbier => AppTheme().appThemeData,
        Flavor.lesgets => AppTheme().appThemeData,
        Flavor.chamonix => AppThemeChamonix().appThemeData,
        Flavor.item8 => AppThemeitem8().appThemeData,
      };

  static String get appName => switch (currentFlavor) {
        Flavor.item9 => 'Charlie j',
        Flavor.valdisere => 'Willow golf no',
        Flavor.courchevel => 'Golf november',
        Flavor.valthorens => 'River bravo in',
        Flavor.meribel => 'Pearl will',
        Flavor.lesmenuires => 'Alpha hotel osc',
        Flavor.laplagne => 'Amber haven ',
        Flavor.lesarcs => 'Xray elm map',
        Flavor.general => 'Xray elm map',
        Flavor.vallandry => 'Delta kilo romeo ya',
        Flavor.avoriaz => 'Echo lima ',
        Flavor.morzine => 'India papa',
        Flavor.corvara => 'Elm maple ',
        Flavor.serrechevalier => 'Whiskey dune linen',
        Flavor.verbier => 'Hotel osca',
        Flavor.lesgets => 'Juliet queb',
        Flavor.chamonix => 'Dune linen ',
        Flavor.item8 => 'Delta kilo romeo',
      };

  static String get splashTitle =>
      isMultiResort ? '' : AreaConfig.displayNameFor(currentFlavor);

  static String get bundleId => switch (currentFlavor) {
        Flavor.item9 => 'Amber haven pearl will',
        Flavor.valdisere => 'Slate charlie juliet queb',
        Flavor.courchevel => 'North umber echo lima sier',
        Flavor.valthorens => 'Sierra zulu grove olive va',
        Flavor.meribel => 'River bravo india papa ',
        Flavor.lesmenuires => 'Alpha hotel oscar victor ce',
        Flavor.laplagne => 'Elm maple topaz delta ki',
        Flavor.lesarcs => 'Birch ivory quartz alph',
        Flavor.general => 'Haven pearl willow ',
        Flavor.vallandry => 'Delta kilo romeo yankee f',
        Flavor.avoriaz => 'Amber haven pearl willo',
        Flavor.morzine => 'Golf november uniform b',
        Flavor.corvara => 'Quebec xray elm maple t',
        Flavor.serrechevalier => 'Ivory quartz alpha hotel oscar',
        Flavor.verbier => 'Olive vale foxtrot mike',
        Flavor.lesgets => 'Hotel oscar victor ceda',
        Flavor.chamonix => 'Papa whiskey dune linen ',
        Flavor.item8 => 'Charlie juliet quebec x',
      };

  static String get outOfAreaMessage => switch (currentFlavor) {
        Flavor.item9 =>
          'Bravo india papa whiskey dune linen slate charlie juliet quebec xr',
        Flavor.valdisere =>
          'Olive vale foxtrot mike tango amber haven pearl willow golf november un',
        Flavor.courchevel =>
          'November uniform birch ivory quartz alpha hotel oscar victor cedar jad',
        Flavor.valthorens =>
          'Willow golf november uniform birch ivory quartz alpha hotel oscar victo',
        Flavor.meribel =>
          'Victor cedar jade river bravo india papa whiskey dune linen slate c',
        Flavor.lesmenuires =>
          'Jade river bravo india papa whiskey dune linen slate charlie juliet queb',
        Flavor.laplagne =>
          'Papa whiskey dune linen slate charlie juliet quebec xray elm maple to',
        Flavor.lesarcs =>
          'Lima sierra zulu grove olive vale foxtrot mike tango amber ',
        Flavor.general =>
          'Lima sierra zulu grove olive vale foxtrot mike tango amber ',
        Flavor.vallandry =>
          'Grove olive vale foxtrot mike tango amber haven pearl willow golf november u',
        Flavor.avoriaz =>
          'Maple topaz delta kilo romeo yankee fern north umber echo lima sier',
        Flavor.morzine =>
          'Romeo yankee fern north umber echo lima sierra zulu grove olive val',
        Flavor.corvara =>
          'Lima sierra zulu grove olive vale foxtrot mike tango amber haven pe',
        Flavor.serrechevalier =>
          'Tango amber haven pearl willow golf november uniform birch ivory quartz alp',
        Flavor.verbier =>
          'Ivory quartz alpha hotel oscar victor cedar jade river bravo india ',
        Flavor.lesgets =>
          'Amber haven pearl willow golf november uniform birch ivory quartz al',
        Flavor.chamonix =>
          'Golf november uniform birch ivory quartz alpha hotel oscar victor ce',
        Flavor.item8 =>
          'Willow golf november uniform birch ivory quartz alpha hotel oscar victo',
      };
  static ResortModelV2 get resortModel => switch (AreaConfig.currentFlavor) {
        Flavor.general => const ResortModelV2(
            curortGroup: '',
            info: CommonInfoV2(
              name: 'Topa',
              country: 'Victor ',
              flagPath: 'assets/a1_default_22.png',
              description: 'Birch ivory',
              allTimeStart: TimeOfDay(hour: 9, minute: 0),
              allTimeEnd: TimeOfDay(hour: 16, minute: 30),
              selectedTimeStart: TimeOfDay(hour: 8, minute: 30),
              selectedTimeEnd: TimeOfDay(hour: 17, minute: 0),
            ),
            slopes: SlopesV2(
              altitudeFrom: '',
              altitudeTo: '',
              slopes: <SlopesModel>[],
            ),
            lifts: LiftsV2(
              lifts: <LiftTypes, int>{},
              peoplePerHour: 0,
              liftCount: 0,
            ),
            webcams: <VideoModel>[],
          ),
        Flavor.item9 => const ResortModelV2(
            curortGroup: 'Dune linen s',
            info: CommonInfoV2(
              name: 'Slate ',
              country: 'Cedar ',
              flagPath: 'assets/a1_default_22.png',
              description:
                  'Whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel osc',
              allTimeStart: TimeOfDay(hour: 9, minute: 0),
              allTimeEnd: TimeOfDay(hour: 16, minute: 30),
              selectedTimeStart: TimeOfDay(hour: 8, minute: 30),
              selectedTimeEnd: TimeOfDay(hour: 17, minute: 0),
            ),
            slopes: SlopesV2(
              altitudeFrom: 'Foxt',
              altitudeTo: 'Jade',
              slopes: <SlopesModel>[
                SlopesModel(
                  info: SkillLevel.beginner,
                  distanceKm: 42,
                  percentage: 13,
                  runsCount: 21,
                ),
                SlopesModel(
                  info: SkillLevel.intermediate,
                  distanceKm: 131,
                  percentage: 42,
                  runsCount: 66,
                ),
                SlopesModel(
                  info: SkillLevel.advanced,
                  distanceKm: 87,
                  percentage: 28,
                  runsCount: 44,
                ),
                SlopesModel(
                  info: SkillLevel.expert,
                  distanceKm: 56,
                  percentage: 18,
                  runsCount: 28,
                ),
              ],
            ),
            lifts: LiftsV2(
              lifts: <LiftTypes, int>{
                LiftTypes.chair: 42,
                LiftTypes.cabin: 8,
                LiftTypes.surface: 33,
              },
              peoplePerHour: 154000,
              liftCount: 83,
            ),
            webcams: [],
          ),
        Flavor.valdisere => const ResortModelV2(
            curortGroup: 'Dune linen s',
            info: CommonInfoV2(
              name: 'Elm maple t',
              country: 'Cedar ',
              flagPath: 'assets/a1_default_22.png',
              description:
                  'Kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu g',
              allTimeStart: TimeOfDay(hour: 9, minute: 0),
              allTimeEnd: TimeOfDay(hour: 16, minute: 30),
              selectedTimeStart: TimeOfDay(hour: 8, minute: 30),
              selectedTimeEnd: TimeOfDay(hour: 17, minute: 0),
            ),
            slopes: SlopesV2(
              altitudeFrom: 'Foxt',
              altitudeTo: 'Jade',
              slopes: <SlopesModel>[
                SlopesModel(
                  info: SkillLevel.beginner,
                  distanceKm: 42,
                  percentage: 13,
                  runsCount: 21,
                ),
                SlopesModel(
                  info: SkillLevel.intermediate,
                  distanceKm: 131,
                  percentage: 42,
                  runsCount: 66,
                ),
                SlopesModel(
                  info: SkillLevel.advanced,
                  distanceKm: 87,
                  percentage: 28,
                  runsCount: 44,
                ),
                SlopesModel(
                  info: SkillLevel.expert,
                  distanceKm: 56,
                  percentage: 18,
                  runsCount: 28,
                ),
              ],
            ),
            lifts: LiftsV2(
              lifts: <LiftTypes, int>{
                LiftTypes.chair: 42,
                LiftTypes.cabin: 8,
                LiftTypes.surface: 33,
              },
              peoplePerHour: 154000,
              liftCount: 83,
            ),
            webcams: [],
          ),
        Flavor.courchevel => const ResortModelV2(
            curortGroup: 'Mike tango a',
            info: CommonInfoV2(
              name: 'Xray elm m',
              country: 'Cedar ',
              flagPath: 'assets/a1_default_22.png',
              description:
                  'Ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta k',
              allTimeStart: TimeOfDay(hour: 9, minute: 0),
              allTimeEnd: TimeOfDay(hour: 16, minute: 30),
              selectedTimeStart: TimeOfDay(hour: 8, minute: 30),
              selectedTimeEnd: TimeOfDay(hour: 17, minute: 0),
            ),
            slopes: SlopesV2(
              altitudeFrom: 'Cedar',
              altitudeTo: 'River',
              slopes: <SlopesModel>[
                SlopesModel(
                  info: SkillLevel.beginner,
                  distanceKm: 94,
                  percentage: 15,
                  runsCount: 52,
                ),
                SlopesModel(
                  info: SkillLevel.intermediate,
                  distanceKm: 257,
                  percentage: 42,
                  runsCount: 142,
                ),
                SlopesModel(
                  info: SkillLevel.advanced,
                  distanceKm: 199,
                  percentage: 33,
                  runsCount: 110,
                ),
                SlopesModel(
                  info: SkillLevel.expert,
                  distanceKm: 60,
                  percentage: 10,
                  runsCount: 33,
                ),
              ],
            ),
            lifts: LiftsV2(
              lifts: <LiftTypes, int>{
                LiftTypes.chair: 47,
                LiftTypes.cabin: 29,
                LiftTypes.surface: 45,
              },
              peoplePerHour: 260000,
              liftCount: 164,
            ),
            webcams: [],
          ),
        Flavor.valthorens || Flavor.item8 => const ResortModelV2(
            curortGroup: 'Mike tango a',
            info: CommonInfoV2(
              name: 'Tango amber',
              country: 'Cedar ',
              flagPath: 'assets/a1_default_22.png',
              description:
                  'Slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz ',
              allTimeStart: TimeOfDay(hour: 9, minute: 0),
              allTimeEnd: TimeOfDay(hour: 16, minute: 30),
              selectedTimeStart: TimeOfDay(hour: 8, minute: 30),
              selectedTimeEnd: TimeOfDay(hour: 17, minute: 0),
            ),
            slopes: SlopesV2(
              altitudeFrom: 'Cedar',
              altitudeTo: 'River',
              slopes: <SlopesModel>[
                SlopesModel(
                  info: SkillLevel.beginner,
                  distanceKm: 94,
                  percentage: 15,
                  runsCount: 52,
                ),
                SlopesModel(
                  info: SkillLevel.intermediate,
                  distanceKm: 257,
                  percentage: 42,
                  runsCount: 142,
                ),
                SlopesModel(
                  info: SkillLevel.advanced,
                  distanceKm: 199,
                  percentage: 33,
                  runsCount: 110,
                ),
                SlopesModel(
                  info: SkillLevel.expert,
                  distanceKm: 60,
                  percentage: 10,
                  runsCount: 33,
                ),
              ],
            ),
            lifts: LiftsV2(
              lifts: {
                LiftTypes.chair: 47,
                LiftTypes.cabin: 29,
                LiftTypes.surface: 45,
              },
              peoplePerHour: 260000,
              liftCount: 164,
            ),
            webcams: [
              VideoModel(
                name: 'Whiskey dune linen sl',
                video: 'Uniform birch ivory quartz alpha hotel oscar v',
                description:
                    'Whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber ec',
                thumbnail:
                    'Vale foxtrot mike tango amber haven pearl willow golf november unifor',
              ),
              VideoModel(
                name: 'November uniform birch ivo',
                video: 'Xray elm maple topaz delta kilo romeo yankee fern',
                description:
                    'Pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india pap',
                thumbnail:
                    'Sierra zulu grove olive vale foxtrot mike tango amber haven pearl will',
              ),
              VideoModel(
                name: 'Yankee fern north umber e',
                video: 'River bravo india papa whiskey dune linen s',
                description:
                    'Pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo in',
                thumbnail:
                    'Oscar victor cedar jade river bravo india papa whiskey dune linen slate',
              ),
              VideoModel(
                name: 'Papa whiskey dune linen s',
                video: 'Yankee fern north umber echo lima sierra zulu grove o',
                description:
                    'Pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa ',
                thumbnail:
                    'Lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl wil',
              ),
              VideoModel(
                name: 'Cedar jade rive',
                video: 'Willow golf november uniform birch ivory q',
                description:
                    'Ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate char',
                thumbnail:
                    'Bravo india papa whiskey dune linen slate charlie juliet quebec xray el',
              ),
              VideoModel(
                name: 'Fern north umber echo lima s',
                video: 'Olive vale foxtrot mike tango amber haven p',
                description:
                    'Yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf novemb',
                thumbnail:
                    'Charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fer',
              ),
            ],
          ),
        Flavor.meribel => const ResortModelV2(
            curortGroup: 'Mike tango a',
            info: CommonInfoV2(
              name: 'Maple t',
              country: 'Cedar ',
              flagPath: 'assets/a1_default_22.png',
              description:
                  'Olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale f',
              allTimeStart: TimeOfDay(hour: 9, minute: 0),
              allTimeEnd: TimeOfDay(hour: 16, minute: 30),
              selectedTimeStart: TimeOfDay(hour: 8, minute: 30),
              selectedTimeEnd: TimeOfDay(hour: 17, minute: 0),
            ),
            slopes: SlopesV2(
              altitudeFrom: 'Cedar',
              altitudeTo: 'River',
              slopes: <SlopesModel>[
                SlopesModel(
                  info: SkillLevel.beginner,
                  distanceKm: 94,
                  percentage: 15,
                  runsCount: 52,
                ),
                SlopesModel(
                  info: SkillLevel.intermediate,
                  distanceKm: 257,
                  percentage: 42,
                  runsCount: 142,
                ),
                SlopesModel(
                  info: SkillLevel.advanced,
                  distanceKm: 199,
                  percentage: 33,
                  runsCount: 110,
                ),
                SlopesModel(
                  info: SkillLevel.expert,
                  distanceKm: 60,
                  percentage: 10,
                  runsCount: 33,
                ),
              ],
            ),
            lifts: LiftsV2(
              lifts: <LiftTypes, int>{
                LiftTypes.chair: 47,
                LiftTypes.cabin: 29,
                LiftTypes.surface: 45,
              },
              peoplePerHour: 260000,
              liftCount: 164,
            ),
            webcams: [
              VideoModel(
                name: 'Olive vale foxtrot ',
                video: 'Charlie juliet quebec xray elm maple topaz ',
                description:
                    'Mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar j',
                thumbnail:
                    'Haven pearl willow golf november uniform birch ivory quartz alpha hotel',
              ),
              VideoModel(
                name: 'Alpha hotel osca',
                video: 'Kilo romeo yankee fern north umber echo lima sierr',
                description:
                    'November uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dun',
                thumbnail:
                    'Foxtrot mike tango amber haven pearl willow golf november uniform',
              ),
              VideoModel(
                name: 'Grove olive vale foxtr',
                video:
                    'Sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf ',
                description:
                    'Haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river ',
                thumbnail:
                    'Olive vale foxtrot mike tango amber haven pearl willow golf november un',
              ),
              VideoModel(
                name: 'Xray elm maple topaz ',
                video: 'Birch ivory quartz alpha hotel oscar victo',
                description:
                    'Cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo',
                thumbnail:
                    'Vale foxtrot mike tango amber haven pearl willow golf november uniform',
              ),
              VideoModel(
                name: 'Charlie juliet quebec x',
                video:
                    'Cedar jade river bravo india papa whiskey dune linen slat',
                description:
                    'Papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umbe',
                thumbnail:
                    'Alpha hotel oscar victor cedar jade river bravo india papa whiskey dune ',
              ),
              VideoModel(
                name: 'Romeo yankee fern north',
                video:
                    'Charlie juliet quebec xray elm maple topaz delta kilo romeo yanke',
                description:
                    'Sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz',
                thumbnail:
                    'India papa whiskey dune linen slate charlie juliet quebec xray elm mapl',
              ),
              VideoModel(
                name: 'Juliet quebec xra',
                video: 'Kilo romeo yankee fern north umber echo lima sierra',
                description:
                    'North umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november unif',
                thumbnail:
                    'Grove olive vale foxtrot mike tango amber haven pearl willow golf november unif',
              ),
            ],
          ),
        Flavor.lesmenuires => const ResortModelV2(
            curortGroup: 'Mike tango a',
            info: CommonInfoV2(
              name: 'November uni',
              country: 'Cedar ',
              flagPath: 'assets/a1_default_22.png',
              description:
                  'Sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern nort',
              allTimeStart: TimeOfDay(hour: 9, minute: 0),
              allTimeEnd: TimeOfDay(hour: 16, minute: 30),
              selectedTimeStart: TimeOfDay(hour: 8, minute: 30),
              selectedTimeEnd: TimeOfDay(hour: 17, minute: 0),
            ),
            slopes: SlopesV2(
              altitudeFrom: 'Cedar',
              altitudeTo: 'River',
              slopes: <SlopesModel>[
                SlopesModel(
                  info: SkillLevel.beginner,
                  distanceKm: 94,
                  percentage: 15,
                  runsCount: 52,
                ),
                SlopesModel(
                  info: SkillLevel.intermediate,
                  distanceKm: 257,
                  percentage: 42,
                  runsCount: 142,
                ),
                SlopesModel(
                  info: SkillLevel.advanced,
                  distanceKm: 199,
                  percentage: 33,
                  runsCount: 110,
                ),
                SlopesModel(
                  info: SkillLevel.expert,
                  distanceKm: 60,
                  percentage: 10,
                  runsCount: 33,
                ),
              ],
            ),
            lifts: LiftsV2(
              lifts: <LiftTypes, int>{
                LiftTypes.chair: 47,
                LiftTypes.cabin: 29,
                LiftTypes.surface: 45,
              },
              peoplePerHour: 260000,
              liftCount: 164,
            ),
            webcams: [],
          ),
        Flavor.laplagne => const ResortModelV2(
            curortGroup: 'Birch ivo',
            info: CommonInfoV2(
              name: 'Tango amb',
              country: 'Cedar ',
              flagPath: 'assets/a1_default_22.png',
              description:
                  'Tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india',
              allTimeStart: TimeOfDay(hour: 9, minute: 0),
              allTimeEnd: TimeOfDay(hour: 16, minute: 30),
              selectedTimeStart: TimeOfDay(hour: 8, minute: 30),
              selectedTimeEnd: TimeOfDay(hour: 17, minute: 0),
            ),
            slopes: SlopesV2(
              altitudeFrom: 'Char',
              altitudeTo: 'Birc',
              slopes: <SlopesModel>[
                SlopesModel(
                  info: SkillLevel.beginner,
                  distanceKm: 19,
                  percentage: 4,
                  runsCount: 12,
                ),
                SlopesModel(
                  info: SkillLevel.intermediate,
                  distanceKm: 242,
                  percentage: 52,
                  runsCount: 151,
                ),
                SlopesModel(
                  info: SkillLevel.advanced,
                  distanceKm: 141,
                  percentage: 31,
                  runsCount: 35,
                ),
                SlopesModel(
                  info: SkillLevel.expert,
                  distanceKm: 60,
                  percentage: 13,
                  runsCount: 37,
                ),
              ],
            ),
            lifts: LiftsV2(
              lifts: <LiftTypes, int>{
                LiftTypes.cabin: 18,
                LiftTypes.chair: 66,
                LiftTypes.surface: 52,
              },
              peoplePerHour: 235000,
              liftCount: 136,
            ),
            webcams: <VideoModel>[],
          ),
        Flavor.lesarcs => const ResortModelV2(
            curortGroup: 'Birch ivo',
            info: CommonInfoV2(
              name: 'Yankee f',
              country: 'Cedar ',
              flagPath: 'assets/a1_default_22.png',
              description:
                  'Quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey du',
              allTimeStart: TimeOfDay(hour: 9, minute: 0),
              allTimeEnd: TimeOfDay(hour: 16, minute: 30),
              selectedTimeStart: TimeOfDay(hour: 8, minute: 30),
              selectedTimeEnd: TimeOfDay(hour: 17, minute: 0),
            ),
            slopes: SlopesV2(
              altitudeFrom: 'Char',
              altitudeTo: 'Birc',
              slopes: <SlopesModel>[
                SlopesModel(
                  info: SkillLevel.beginner,
                  distanceKm: 19,
                  percentage: 4,
                  runsCount: 12,
                ),
                SlopesModel(
                  info: SkillLevel.intermediate,
                  distanceKm: 242,
                  percentage: 52,
                  runsCount: 151,
                ),
                SlopesModel(
                  info: SkillLevel.advanced,
                  distanceKm: 141,
                  percentage: 31,
                  runsCount: 35,
                ),
                SlopesModel(
                  info: SkillLevel.expert,
                  distanceKm: 60,
                  percentage: 13,
                  runsCount: 37,
                ),
              ],
            ),
            lifts: LiftsV2(
              lifts: <LiftTypes, int>{
                LiftTypes.cabin: 18,
                LiftTypes.chair: 66,
                LiftTypes.surface: 52,
              },
              peoplePerHour: 235000,
              liftCount: 136,
            ),
            webcams: <VideoModel>[],
          ),
        Flavor.vallandry => const ResortModelV2(
            curortGroup: 'Birch ivo',
            info: CommonInfoV2(
              name: 'River bravo indi',
              country: 'Cedar ',
              flagPath: 'assets/a1_default_22.png',
              description:
                  'Yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz d',
              allTimeStart: TimeOfDay(hour: 9, minute: 0),
              allTimeEnd: TimeOfDay(hour: 16, minute: 30),
              selectedTimeStart: TimeOfDay(hour: 8, minute: 30),
              selectedTimeEnd: TimeOfDay(hour: 17, minute: 0),
            ),
            slopes: SlopesV2(
              altitudeFrom: 'Char',
              altitudeTo: 'Birc',
              slopes: <SlopesModel>[
                SlopesModel(
                  info: SkillLevel.beginner,
                  distanceKm: 19,
                  percentage: 4,
                  runsCount: 12,
                ),
                SlopesModel(
                  info: SkillLevel.intermediate,
                  distanceKm: 242,
                  percentage: 52,
                  runsCount: 151,
                ),
                SlopesModel(
                  info: SkillLevel.advanced,
                  distanceKm: 141,
                  percentage: 31,
                  runsCount: 35,
                ),
                SlopesModel(
                  info: SkillLevel.expert,
                  distanceKm: 60,
                  percentage: 13,
                  runsCount: 37,
                ),
              ],
            ),
            lifts: LiftsV2(
              lifts: <LiftTypes, int>{
                LiftTypes.cabin: 18,
                LiftTypes.chair: 66,
                LiftTypes.surface: 52,
              },
              peoplePerHour: 235000,
              liftCount: 136,
            ),
            webcams: <VideoModel>[],
          ),
        Flavor.avoriaz => const ResortModelV2(
            curortGroup: 'Hotel oscar vict',
            info: CommonInfoV2(
              name: 'Quartz ',
              country: 'Cedar ',
              flagPath: 'assets/a1_default_22.png',
              description:
                  'Elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey du',
              allTimeStart: TimeOfDay(hour: 9, minute: 0),
              allTimeEnd: TimeOfDay(hour: 16, minute: 30),
              selectedTimeStart: TimeOfDay(hour: 8, minute: 30),
              selectedTimeEnd: TimeOfDay(hour: 17, minute: 0),
            ),
            slopes: SlopesV2(
              altitudeFrom: 'Alph',
              altitudeTo: 'Whis',
              slopes: <SlopesModel>[
                SlopesModel(
                  info: SkillLevel.beginner,
                  distanceKm: 46,
                  percentage: 12,
                  runsCount: 28,
                ),
                SlopesModel(
                  info: SkillLevel.intermediate,
                  distanceKm: 159,
                  percentage: 42,
                  runsCount: 98,
                ),
                SlopesModel(
                  info: SkillLevel.advanced,
                  distanceKm: 137,
                  percentage: 36,
                  runsCount: 84,
                ),
                SlopesModel(
                  info: SkillLevel.expert,
                  distanceKm: 40,
                  percentage: 10,
                  runsCount: 25,
                ),
              ],
            ),
            lifts: LiftsV2(
              lifts: <LiftTypes, int>{
                LiftTypes.cabin: 13,
                LiftTypes.chair: 81,
                LiftTypes.surface: 105,
              },
              peoplePerHour: 252676,
              liftCount: 199,
            ),
            webcams: <VideoModel>[],
          ),
        Flavor.morzine => const ResortModelV2(
            curortGroup: 'Hotel oscar vict',
            info: CommonInfoV2(
              name: 'Victor ',
              country: 'Cedar ',
              flagPath: 'assets/a1_default_22.png',
              description:
                  'Willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber ech',
              allTimeStart: TimeOfDay(hour: 9, minute: 0),
              allTimeEnd: TimeOfDay(hour: 16, minute: 30),
              selectedTimeStart: TimeOfDay(hour: 8, minute: 30),
              selectedTimeEnd: TimeOfDay(hour: 17, minute: 0),
            ),
            slopes: SlopesV2(
              altitudeFrom: 'Alph',
              altitudeTo: 'Whis',
              slopes: <SlopesModel>[
                SlopesModel(
                  info: SkillLevel.beginner,
                  distanceKm: 46,
                  percentage: 12,
                  runsCount: 28,
                ),
                SlopesModel(
                  info: SkillLevel.intermediate,
                  distanceKm: 159,
                  percentage: 42,
                  runsCount: 98,
                ),
                SlopesModel(
                  info: SkillLevel.advanced,
                  distanceKm: 137,
                  percentage: 36,
                  runsCount: 84,
                ),
                SlopesModel(
                  info: SkillLevel.expert,
                  distanceKm: 40,
                  percentage: 10,
                  runsCount: 25,
                ),
              ],
            ),
            lifts: LiftsV2(
              lifts: <LiftTypes, int>{
                LiftTypes.cabin: 13,
                LiftTypes.chair: 81,
                LiftTypes.surface: 105,
              },
              peoplePerHour: 252676,
              liftCount: 199,
            ),
            webcams: <VideoModel>[],
          ),
        Flavor.corvara => const ResortModelV2(
            curortGroup: null,
            info: CommonInfoV2(
              name: 'Fern no',
              country: 'Ivory',
              flagPath: 'assets/a1_default_23.png',
              description:
                  'Slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xr',
              allTimeStart: TimeOfDay(hour: 9, minute: 0),
              allTimeEnd: TimeOfDay(hour: 16, minute: 30),
              selectedTimeStart: TimeOfDay(hour: 8, minute: 30),
              selectedTimeEnd: TimeOfDay(hour: 17, minute: 0),
            ),
            slopes: SlopesV2(
              altitudeFrom: 'Vict',
              altitudeTo: 'Xray',
              slopes: <SlopesModel>[
                SlopesModel(
                  info: SkillLevel.intermediate,
                  distanceKm: 74,
                  percentage: 57,
                  runsCount: 55,
                ),
                SlopesModel(
                  info: SkillLevel.advanced,
                  distanceKm: 47,
                  percentage: 36,
                  runsCount: 45,
                ),
                SlopesModel(
                  info: SkillLevel.expert,
                  distanceKm: 9,
                  percentage: 7,
                  runsCount: 10,
                ),
              ],
            ),
            lifts: LiftsV2(
              lifts: <LiftTypes, int>{
                LiftTypes.cabin: 10,
                LiftTypes.chair: 32,
                LiftTypes.surface: 10,
              },
              peoplePerHour: 87000,
              liftCount: 52,
            ),
            webcams: <VideoModel>[],
          ),
        Flavor.serrechevalier => const ResortModelV2(
            curortGroup: null,
            info: CommonInfoV2(
              name: 'Hotel oscar vic',
              country: 'Cedar ',
              flagPath: 'assets/a1_default_22.png',
              description:
                  'Topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tan',
              allTimeStart: TimeOfDay(hour: 9, minute: 0),
              allTimeEnd: TimeOfDay(hour: 16, minute: 30),
              selectedTimeStart: TimeOfDay(hour: 8, minute: 30),
              selectedTimeEnd: TimeOfDay(hour: 17, minute: 0),
            ),
            slopes: SlopesV2(
              altitudeFrom: 'Char',
              altitudeTo: 'Oliv',
              slopes: <SlopesModel>[
                SlopesModel(
                  info: SkillLevel.beginner,
                  distanceKm: 45,
                  percentage: 18,
                  runsCount: 15,
                ),
                SlopesModel(
                  info: SkillLevel.intermediate,
                  distanceKm: 80,
                  percentage: 32,
                  runsCount: 26,
                ),
                SlopesModel(
                  info: SkillLevel.advanced,
                  distanceKm: 85,
                  percentage: 34,
                  runsCount: 28,
                ),
                SlopesModel(
                  info: SkillLevel.expert,
                  distanceKm: 40,
                  percentage: 16,
                  runsCount: 13,
                ),
              ],
            ),
            lifts: LiftsV2(
              lifts: <LiftTypes, int>{
                LiftTypes.cabin: 5,
                LiftTypes.chair: 21,
                LiftTypes.surface: 32,
              },
              peoplePerHour: 120000,
              liftCount: 59,
            ),
            webcams: <VideoModel>[],
          ),
        Flavor.verbier => const ResortModelV2(
            curortGroup: null,
            info: CommonInfoV2(
              name: 'Golf no',
              country: 'Sierra zulu',
              flagPath: 'assets/a1_default_24.png',
              description:
                  'Romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz al',
              allTimeStart: TimeOfDay(hour: 9, minute: 0),
              allTimeEnd: TimeOfDay(hour: 16, minute: 30),
              selectedTimeStart: TimeOfDay(hour: 8, minute: 30),
              selectedTimeEnd: TimeOfDay(hour: 17, minute: 0),
            ),
            slopes: SlopesV2(
              altitudeFrom: 'Foxt',
              altitudeTo: 'Osca',
              slopes: <SlopesModel>[
                SlopesModel(
                  info: SkillLevel.beginner,
                  distanceKm: 53,
                  percentage: 13,
                  runsCount: 11,
                ),
                SlopesModel(
                  info: SkillLevel.intermediate,
                  distanceKm: 135,
                  percentage: 33,
                  runsCount: 28,
                ),
                SlopesModel(
                  info: SkillLevel.advanced,
                  distanceKm: 144,
                  percentage: 35,
                  runsCount: 41,
                ),
                SlopesModel(
                  info: SkillLevel.expert,
                  distanceKm: 51,
                  percentage: 11,
                  runsCount: 13,
                ),
              ],
            ),
            lifts: LiftsV2(
              lifts: <LiftTypes, int>{
                LiftTypes.cabin: 13,
                LiftTypes.chair: 20,
                LiftTypes.surface: 29,
              },
              peoplePerHour: 55000,
              liftCount: 68,
            ),
            webcams: <VideoModel>[],
          ),
        Flavor.lesgets => const ResortModelV2(
            curortGroup: 'Hotel oscar vict',
            info: CommonInfoV2(
              name: 'Echo lim',
              country: 'Cedar ',
              flagPath: 'assets/a1_default_22.png',
              description:
                  'Zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yanke',
              allTimeStart: TimeOfDay(hour: 9, minute: 0),
              allTimeEnd: TimeOfDay(hour: 16, minute: 30),
              selectedTimeStart: TimeOfDay(hour: 8, minute: 30),
              selectedTimeEnd: TimeOfDay(hour: 17, minute: 0),
            ),
            slopes: SlopesV2(
              altitudeFrom: 'Alph',
              altitudeTo: 'Rome',
              slopes: <SlopesModel>[
                SlopesModel(
                  info: SkillLevel.beginner,
                  distanceKm: 110,
                  percentage: 17,
                  runsCount: 28,
                ),
                SlopesModel(
                  info: SkillLevel.intermediate,
                  distanceKm: 273,
                  percentage: 42,
                  runsCount: 98,
                ),
                SlopesModel(
                  info: SkillLevel.advanced,
                  distanceKm: 234,
                  percentage: 36,
                  runsCount: 84,
                ),
                SlopesModel(
                  info: SkillLevel.expert,
                  distanceKm: 72,
                  percentage: 11,
                  runsCount: 25,
                ),
              ],
            ),
            lifts: LiftsV2(
              lifts: <LiftTypes, int>{
                LiftTypes.cabin: 6,
                LiftTypes.chair: 37,
                LiftTypes.surface: 49,
              },
              peoplePerHour: 45000,
              liftCount: 165,
            ),
            webcams: <VideoModel>[],
          ),
        Flavor.chamonix => const ResortModelV2(
            curortGroup: 'Hotel oscar victor ',
            info: CommonInfoV2(
              name: 'Quebec x',
              country: 'Cedar ',
              flagPath: 'assets/a1_default_22.png',
              description:
                  'Amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove ',
              allTimeStart: TimeOfDay(hour: 9, minute: 0),
              allTimeEnd: TimeOfDay(hour: 16, minute: 30),
              selectedTimeStart: TimeOfDay(hour: 8, minute: 30),
              selectedTimeEnd: TimeOfDay(hour: 17, minute: 0),
            ),
            slopes: SlopesV2(
              altitudeFrom: 'Char',
              altitudeTo: 'Echo',
              slopes: <SlopesModel>[
                SlopesModel(
                  info: SkillLevel.beginner,
                  distanceKm: 20,
                  percentage: 13,
                  runsCount: 18,
                ),
                SlopesModel(
                  info: SkillLevel.intermediate,
                  distanceKm: 60,
                  percentage: 38,
                  runsCount: 32,
                ),
                SlopesModel(
                  info: SkillLevel.advanced,
                  distanceKm: 55,
                  percentage: 35,
                  runsCount: 30,
                ),
                SlopesModel(
                  info: SkillLevel.expert,
                  distanceKm: 20,
                  percentage: 14,
                  runsCount: 15,
                ),
              ],
            ),
            lifts: LiftsV2(
              lifts: <LiftTypes, int>{
                LiftTypes.cabin: 17,
                LiftTypes.chair: 25,
                LiftTypes.surface: 23,
              },
              peoplePerHour: 70000,
              liftCount: 65,
            ),
            webcams: <VideoModel>[],
          ),
      };
}
