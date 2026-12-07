import 'dep_541.dart';
import 'dep_548.dart';
import 'dep_549.dart';
import 'dep_550.dart';
import 'dep_551.dart';
import 'dep_525.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class DeckDetailBody extends StatelessWidget {
  const DeckDetailBody({
    required this.deckId,
    required this.color,
    super.key,
  });

  final int? deckId;
  final int? color;

  @override
  Widget build(BuildContext context) {
    final theme = context.customTheme;
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        final state = context.read<DeckDetailBloc>().state;
        context.pop(state.course?.isFollowing);
      },
      child: BlocListener<DeckDetailBloc, DeckDetailState>(
        listener: (context, state) {
          if (state.isDeletedSuccess) {
            context
              ..pop() // Close loading dialog
              ..goNamed(
                KRoute.profile.name,
                extra: DateTime.now().millisecondsSinceEpoch,
              );
          }
        },
        child: BlocBuilder<DeckDetailBloc, DeckDetailState>(
          builder: (context, state) {
            return AppScaffold(
              topSafeArea: state.course == null,
              appBar: state.course == null
                  ? CustomAppBar(
                      pathName: null,
                      onBack: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.goNamed(KRoute.home.name);
                        }
                      },
                      title: context.l10n.courseDetail,
                    )
                  : null,
              body: BlocSelector<UserWatcherBloc, UserWatcherState, String>(
                selector: (state) {
                  return state.user.id;
                },
                builder: (context, userId) {
                  if (state.failure != null) {
                    return TryAgainWidget(
                      failure: state.failure,
                      onPressed: () {
                        context.read<DeckDetailBloc>().add(
                              DeckDetailEvent.started(
                                deckId: deckId,
                                color: color,
                              ),
                            );
                      },
                    );
                  }
                  final course = state.course;
                  if (state.status.isLoading) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? theme.accentWhite
                            : null,
                      ),
                    );
                  }
                  if (course == null) {
                    return DeckNotFoundWidget(deckId: deckId, color: color);
                  }
                  final isOwner = course.ownerId == userId;
                  final isFollowing = course.isFollowing;
                  return Column(
                    children: [
                      Expanded(
                        child: ListView(
                          physics: const ScrollPhysics(),
                          padding: EdgeInsets.zero,
                          children: [
                            DeckDetailHeader(
                              course: course,
                              isOwner: isOwner,
                            ),
                            if (course.description != null &&
                                course.description!.isNotEmpty) ...[
                              SizedBox(height: 24.h),
                              CourseDescriptionSection(
                                description: course.description!,
                              ),
                            ],
                            if (!isOwner) ...[
                              SizedBox(height: 24.h),
                              CourseAuthorSection(
                                userName: course.ownerUsername ?? '',
                                photo: course.ownerPhoto,
                                autobiography: course.ownerBiography ?? '',
                                userId: course.ownerId ?? '',
                              ),
                            ],
                            SizedBox(height: 40.h),
                          ],
                        ),
                      ),
                      SafeArea(
                        top: false,
                        left: false,
                        right: false,
                        child: Padding(
                          padding: EdgeInsets.only(
                            bottom: 16.h,
                            left: 16.w,
                            right: 16.w,
                            top: 10.h,
                          ),
                          child: SizedBox(
                            height: 48.h,
                            child: AppButton(
                              text: isFollowing
                                  ? l10n.following
                                  : l10n.followPlus,
                              onPressed: () {
                                context.dialog.followOperationDialog(
                                  deckTitle: course.title,
                                  isFollowing: isFollowing,
                                  deckId: course.id,
                                  onAction: ({required bool isFollowing}) =>
                                      context.read<DeckDetailBloc>().add(
                                            DeckDetailEvent.followRequested(
                                              isFollowing: isFollowing,
                                            ),
                                          ),
                                );
                              },
                              textStyle: AppTextStyle.bodySemi18,
                              background: isFollowing
                                  ? (isDark
                                      ? Colors.transparent
                                      : theme.accentWhite)
                                  : theme.primary500,
                              textColor: isFollowing
                                  ? (isDark
                                      ? theme.accentWhite
                                      : theme.primary500)
                                  : theme.accentWhite,
                              borderColor: isFollowing
                                  ? (isDark
                                      ? theme.accentWhite.withValues(alpha: 0.8)
                                      : theme.primary500)
                                  : theme.primary500,
                              borderWidth: 1.w,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
