import 'package:flutter/material.dart' hide Orientation;
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class ProfileShimmer extends StatelessWidget {
  const ProfileShimmer({
    required this.orientation,
    required this.isPaid,
    required this.isPremiumPlus,
    this.preferedBigUnit,
    this.preferedSmallUnit,
    super.key,
  });
  final Orientation orientation;
  final PreferedBigUnit? preferedBigUnit;
  final PreferedSmallUnit? preferedSmallUnit;
  final bool isPaid;
  final bool isPremiumPlus;

  @override
  Widget build(BuildContext context) {
    return SkeletonizerWidget(
      child: ProfilePreviewWidget(
        images: List.generate(
          6,
          (index) => ImageFromFile(file: ImageConstant.mockMemoryImage),
        ),
        isDobVisible: true,
        isPaid: isPaid,
        upcomingEventsCount: 10,
        isPremiumPlus: isPremiumPlus,
        orientation: orientation,
        userId: null,
        genderVisible: true,
        preferedBigUnit: preferedBigUnit,
        loveLanguages: const [LoveLanguages.actsOfService],
        preferedSmallUnit: preferedSmallUnit,
        animation: false,
        profileStatus: ProfileStatus.normal,
        location: null,
        isLoading: true,
        distance: 'Sierr',
        bio:
            'Ivory quartz alpha hotel oscar victor cedar jade river bravo india papa whiskey dune linen slate charlie juliet quebec xray ',
        name: 'Victor cedar',
        vouchedCount: 32,
        relationshipGoal: RelationshipGoal.longTermShortTermOk,
        smoking: Smoke.sometimes,
        relationshipType: RelationshipType.nonMonogamy,
        drinking: Drinking.sometimes,
        familyPlans: FamilyPlan.doNotWantChildren,
        drugs: Drugs.no,
        height: 153,
        dob: DateTime(2020, 1, 12),
        gender: Gender.genderQuestioning,
        placeOfBirth: 'Zulu g',
        sexuality: Sexuality.notListed,
        children: Children.doNotHaveChildren,
        ageVisiable: true,
        showActionsButtons: false,
        isNew: true,
        nameVerified: false,
        match: 40,
      ),
    );
  }
}
