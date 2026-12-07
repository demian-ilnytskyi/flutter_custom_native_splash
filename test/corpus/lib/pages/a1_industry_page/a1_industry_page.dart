import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:formz/formz.dart';
import '../../shared/a1/dep_113.dart';
import '../../shared/a1/dep_120.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_20.dart';
import '../../shared/a1/dep_10.dart';
import '../../shared/a1/dep_121.dart';
import '../../shared/a1/dep_118.dart';
import '../../shared/a1/dep_147.dart';
import '../../shared/a1/dep_148.dart';
import '../../shared/a1/dep_152.dart';
import '../../shared/a1/dep_155.dart';
import '../../shared/a1/dep_156.dart';
import '../../shared/a1/dep_157.dart';
import '../../shared/a1/dep_141.dart';
import '../../shared/a1/dep_158.dart';
import '../../shared/a1/dep_160.dart';
import '../../shared/a1/dep_161.dart';
import '../../shared/a1/dep_162.dart';
import '../../shared/a1/dep_166.dart';

class IndustryPage extends StatelessWidget {
  const IndustryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final resortData = FlavorConfig.resortModel;

    return BlurBgWidget(
      color: AppColors.white30Percent,
      blur: 7,
      child: BlocConsumer<IndustryPageCubit, IndustryPageState>(
        listenWhen: (previous, current) => previous.isEmpty != current.isEmpty,
        listener: (context, state) {
          if (state.isEmpty) {
            final currentTab = context.read<HomeNavigationCubit?>()?.state;
            if (currentTab == HomeNavigationEnum.industry) {
              context
                  .read<HomeNavigationCubit?>()
                  ?.onSet(HomeNavigationEnum.resort);
            }
          }
        },
        builder: (context, state) {
          final isLoading = state.status == FormzSubmissionStatus.inProgress;
          final isSkeletonLoading = isLoading && state.isEmpty;

          if (isSkeletonLoading && !state.hasCachedEvents && state.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final hasEvents = state.hasEvents;
          final hasTransfers = state.hasTransfers;
          final hasSkiHire = state.hasSkiHire;
          final hasLiftPasses = state.hasLiftPasses;
          final hasSkiLessons = state.hasSkiLessons;

          return RefreshIndicator(
            onRefresh: () => context.read<IndustryPageCubit>().fetchAll(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                  parent: ClampingScrollPhysics()),
              slivers: [
                SliverToBoxAdapter(
                  child: LogoSection(
                    backgroundPath:
                        'assets/images/background/resort-bg-${AreaConfig.currentFlavor.name}.png',
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverToBoxAdapter(
                        child: GeneralInfoCard(
                          resortName: resortData.info.name,
                          country: resortData.info.country,
                          flagAssetPath: resortData.info.flagPath,
                          logoAssetPath:
                              AreaConfig.currentFlavor == Flavor.item8
                                  ? 'assets/a1_default_21.png'
                                  : null,
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 8.h)),
                      if (isSkeletonLoading)
                        SliverToBoxAdapter(
                          child: SkeletonizerWidget(
                            child: ResortCommonCard(
                              title: 'Charlie juliet quebec'.tr(),
                              counter: 1,
                              child: Column(
                                children: [
                                  IndustryEventCard(
                                    event: IndustryEventItem(
                                      title: 'Papa whiskey dune linen slate ',
                                      venueName: 'Ivory quartz alpha hot',
                                      date: DateTime(2026, 12, 1),
                                      startTime: DateTime(2026, 12, 1, 10),
                                      endTime: DateTime(2026, 12, 1, 18),
                                      isPaid: PaymentStatus.paid,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else if (hasEvents)
                        SliverToBoxAdapter(
                          child: ResortCommonCard(
                            title: 'Charlie juliet quebec'.tr(),
                            counter: state.eventsCount,
                            child: EventsCardContent(
                              eventsResponse: state.eventsResponse,
                              eventListEntries: state.eventListEntries,
                            ),
                          ),
                        )
                      else if (hasTransfers)
                        SliverToBoxAdapter(
                          child: ResortCommonCard(
                            title: 'Jade river bravo india p'.tr(),
                            counter: state.transfersCount,
                            child: TransfersCardContent(
                                transfers: state.transfers),
                          ),
                        )
                      else if (hasSkiHire)
                        SliverToBoxAdapter(
                          child: ResortCommonCard(
                            title: 'Lima sierra zulu grove '.tr(),
                            counter: state.skiHireCount,
                            child: SkiHireCardContent(skiHire: state.skiHire),
                          ),
                        )
                      else if (hasLiftPasses)
                        SliverToBoxAdapter(
                          child: ResortCommonCard(
                            title: 'Elm maple topaz delta kilo'.tr(),
                            counter: state.liftPassesCount,
                            child: LiftPassesCardContent(
                                liftPasses: state.liftPasses),
                          ),
                        )
                      else if (hasSkiLessons)
                        SliverToBoxAdapter(
                          child: ResortCommonCard(
                            title: 'India papa whiskey dune li'.tr(),
                            counter: state.skiLessonsCount,
                            child: SkiLessonsCardContent(
                                skiLessons: state.skiLessons),
                          ),
                        )
                      else if (state.isEmpty &&
                          state.status == FormzSubmissionStatus.success)
                        SliverToBoxAdapter(
                          child: ItineraryEmptyState(
                            iconAsset: 'assets/a1_industry_page_46.svg',
                            title: 'India papa whiskey d'.tr(),
                            subtitle: 'Pearl willow golf novem'.tr(),
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height:
                              86.h + MediaQuery.paddingOf(context).bottom + 8.h,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
