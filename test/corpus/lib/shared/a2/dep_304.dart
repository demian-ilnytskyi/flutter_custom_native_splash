import 'dart:async';
import 'dart:developer';

import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  debugLogDiagnostics: !Config.isReleaseMode,
  errorBuilder: (context, state) {
    SomeFailure.value(
      error: state.error?.message ?? 'Haven pearl w',
      stack: StackTrace.current,
      data: 'uri: ${state.uri}',
      errorLevel: ErrorLevelEnum.warning,
      tag: 'Foxtrot mike', // Tag to identify non-async exceptions
      tagKey: 'Quebec xr', // Key for identifying error location/source
    );
    return const ErrorScreen();
  },
  refreshListenable: GoRouterRefreshStream(
    GetIt.instance<AuthenticationBloc>().stream,
  ),
  redirectLimit: 3,
  observers: [
    if (Config.isReleaseMode)
      item12AnalyticsObserver(
        analytics: item12Analytics.instance,
        onError: (error) => log(
          'item12 Analytics error: ${error.code}',
          error:
              'Message: ${error.message},Detail ${error.details},'
              ' StackTrace ${error.stacktrace}',
          name: 'Linen slate charlie julie',
          sequenceNumber: 1,
          level: 200,
        ),
      ),
  ],
  initialLocation: AppRoutes.welcome.path,
  routes: [
    // -------------------------------------------------------------------------
    // AUTHENTICATION GROUP (/auth)
    // -------------------------------------------------------------------------
    GoRoute(
      name: AppRoutes.welcome.name,
      path: AppRoutes.welcome.path,
      redirect: _authenticationRedirect,
      pageBuilder: (context, state) =>
          PageTransitionHelper.buildSlideTransition(
            child: const AppWelcomeScreen(),
            state: state,
          ),
      routes: [
        GoRoute(
          name: AppRoutes.login.name,
          path: AppRoutes.login.path,
          pageBuilder: (context, state) =>
              PageTransitionHelper.buildSlideTransition(
                child: const LoginScreen(),
                state: state,
              ),
          routes: [
            GoRoute(
              name: AppRoutes.loginEmail.name,
              path: AppRoutes.loginEmail.path,
              pageBuilder: (context, state) =>
                  PageTransitionHelper.buildSlideTransition(
                    child: const LoginEmailScreen(),
                    state: state,
                  ),
              routes: [
                GoRoute(
                  name: AppRoutes.forgotPassword.name,
                  path: AppRoutes.forgotPassword.path,
                  pageBuilder: (context, state) =>
                      PageTransitionHelper.buildSlideTransition(
                        child: ForgotPasswordScreen(
                          email: state.uri.queryParameters[UrlParameters.email],
                        ),
                        state: state,
                      ),
                  routes: [
                    GoRoute(
                      name: AppRoutes.resetPassword.name,
                      path: AppRoutes.resetPassword.path,
                      pageBuilder: (context, state) =>
                          PageTransitionHelper.buildSlideTransition(
                            child: ResetPasswordScreen(
                              code:
                                  state.uri.queryParameters[UrlParameters
                                      .verificationCode],
                            ),
                            state: state,
                          ),
                    ),
                  ],
                ),
              ],
            ),
            GoRoute(
              name: AppRoutes.signInPhoneNumber.name,
              path: AppRoutes.signInPhoneNumber.path,
              pageBuilder: (context, state) =>
                  PageTransitionHelper.buildSlideTransition(
                    child: const PhoneNumberInputScreen(isSignUp: false),
                    state: state,
                  ),
            ),
          ],
        ),
        GoRoute(
          name: AppRoutes.signUp.name,
          path: AppRoutes.signUp.path,
          pageBuilder: (context, state) =>
              PageTransitionHelper.buildSlideTransition(
                child: const SignUpScreen(),
                state: state,
              ),
          routes: [
            GoRoute(
              name: AppRoutes.signUpEmail.name,
              path: AppRoutes.signUpEmail.path,
              pageBuilder: (context, state) =>
                  PageTransitionHelper.buildSlideTransition(
                    child: const SignUpEmailScreen(),
                    state: state,
                  ),
            ),
            GoRoute(
              name: AppRoutes.signUpPhoneNumber.name,
              path: AppRoutes.signUpPhoneNumber.path,
              pageBuilder: (context, state) =>
                  PageTransitionHelper.buildSlideTransition(
                    child: const PhoneNumberInputScreen(isSignUp: true),
                    state: state,
                  ),
            ),
          ],
        ),
      ],
    ),

    GoRoute(
      path: AppRoutes.referralEnter.path,
      name: AppRoutes.referralEnter.name,
      redirect: _tutorialRedirect,
      pageBuilder: (context, state) =>
          PageTransitionHelper.buildSlideTransition(
            child: const ReferalCodeScreen(),
            state: state,
          ),
      routes: [
        // GoRoute(
        //   path: AppRoutes.voucherEnter.path,
        //   name: AppRoutes.voucherEnter.name,
        //   pageBuilder: (context, state) =>
        //       PageTransitionHelper.buildSlideTransition(
        //         child: const VouchCodeScreen(),
        //         state: state,
        //       ),
        //   routes: [
        GoRoute(
          path: AppRoutes.tutorialPreInstructions.path,
          name: AppRoutes.tutorialPreInstructions.name,
          pageBuilder: (context, state) =>
              PageTransitionHelper.buildSlideTransition(
                child: const TutorialPreInstructionsScreen(),
                state: state,
              ),
          routes: [
            GoRoute(
              path: AppRoutes.locationPermission.path,
              name: AppRoutes.locationPermission.name,
              pageBuilder: (context, state) =>
                  PageTransitionHelper.buildSlideTransition(
                    child: const LocationPermissionsScreen(),
                    state: state,
                  ),
              routes: [
                GoRoute(
                  path: AppRoutes.tutorial.path,
                  name: AppRoutes.tutorial.name,
                  pageBuilder: (context, state) =>
                      PageTransitionHelper.buildSlideTransition(
                        child: TutorialScreen(
                          voucherCode: state
                              .uri
                              .queryParameters[UrlParameters.voucherCode],
                          referralCode: state
                              .uri
                              .queryParameters[UrlParameters.referralCode],
                        ),
                        state: state,
                      ),
                ),
              ],
            ),
          ],
        ),
        //   ],
        // ),
      ],
    ),

    GoRoute(
      name: AppRoutes.profileSetUpOnboarding.name,
      path: AppRoutes.profileSetUpOnboarding.path,
      redirect: accountSetUpRedirect,
      pageBuilder: (context, state) =>
          PageTransitionHelper.buildSlideTransition(
            child: const ProfileSetUpOnboardingScreen(),
            state: state,
          ),
      routes: [
        GoRoute(
          name: AppRoutes.profileSetUp.name,
          path: AppRoutes.profileSetUp.path,
          pageBuilder: (context, state) =>
              PageTransitionHelper.buildSlideTransition(
                child: const ProfileSetUpScreen(),
                state: state,
              ),
          routes: [
            GoRoute(
              name: AppRoutes.profileSetUpBorn.name,
              path: AppRoutes.profileSetUpBorn.path,
              pageBuilder: (context, state) =>
                  PageTransitionHelper.buildSlideTransition(
                    child: const ProfileSetUpBornScreen(),
                    state: state,
                  ),
              routes: [
                GoRoute(
                  name: AppRoutes.profileSetUpLookingFor.name,
                  path: AppRoutes.profileSetUpLookingFor.path,
                  pageBuilder: (context, state) =>
                      PageTransitionHelper.buildSlideTransition(
                        child: const ProfileSetUpLookingForScreen(),
                        state: state,
                      ),
                  routes: [
                    GoRoute(
                      name: AppRoutes.profileSetUpImages.name,
                      path: AppRoutes.profileSetUpImages.path,
                      pageBuilder: (context, state) =>
                          PageTransitionHelper.buildSlideTransition(
                            child: const ProfileSetUpImagesScreen(),
                            state: state,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    ),

    GoRoute(
      path: AppRoutes.locationPermissionRequest.path,
      name: AppRoutes.locationPermissionRequest.name,
      pageBuilder: (context, state) =>
          PageTransitionHelper.buildSlideTransition(
            child: const LocationPermissionsScreen(onBackPop: true),
            state: state,
          ),
    ),

    GoRoute(
      name: AppRoutes.verify.name,
      path: AppRoutes.verify.path,
      redirect: verifyActionRedirect,
      pageBuilder: (context, state) =>
          PageTransitionHelper.buildSlideTransition(
            child: const SizedBox.shrink(),
            state: state,
          ),
    ),
    GoRoute(
      name: AppRoutes.unverifiedEmail.name,
      path: AppRoutes.unverifiedEmail.path,
      redirect: emailVerifityRedirect,
      pageBuilder: (context, state) =>
          PageTransitionHelper.buildSlideTransition(
            child: const VerifyEmailSendScreen(),
            state: state,
          ),
      routes: [
        GoRoute(
          name: AppRoutes.verifyEmail.name,
          path: AppRoutes.verifyEmail.path,
          pageBuilder: (context, state) =>
              PageTransitionHelper.buildSlideTransition(
                child: VerifyEmailScreen(
                  code:
                      state.uri.queryParameters[UrlParameters
                          .verificationCode] ??
                      '',
                ),
                state: state,
              ),
        ),
      ],
    ),

    // -------------------------------------------------------------------------
    // HOME & MAIN APP GROUP (/)
    // -------------------------------------------------------------------------
    GoRoute(
      name: AppRoutes.home.name,
      path: AppRoutes.home.path, // '/'
      redirect: _unauthenticationRedirect,
      pageBuilder: (context, state) => PageTransitionHelper.buildFadeTransition(
        child: const HomeScreen(),
        state: state,
      ),
      routes: [
        GoRoute(
          name: AppRoutes.likes.name,
          path: AppRoutes.likes.path,
          pageBuilder: (context, state) =>
              PageTransitionHelper.buildFadeTransition(
                child: const LikesScreen(),
                state: state,
              ),
          routes: [
            GoRoute(
              name: AppRoutes.likesDetails.name,
              path: AppRoutes.likesDetails.path,
              pageBuilder: (context, state) {
                final profileId = state.pathParameters[UrlParameters.userId];
                if (profileId == null) {
                  return const MaterialPage(child: ErrorScreen());
                }
                return PageTransitionHelper.buildSlideTransition(
                  child: ProfileDetailsScreen(profileId: profileId),
                  state: state,
                );
              },
            ),
          ],
        ),
        GoRoute(
          name: AppRoutes.chats.name,
          path: AppRoutes.chats.path,
          pageBuilder: (context, state) =>
              PageTransitionHelper.buildFadeTransition(
                child: const ChatsScreen(),
                state: state,
              ),
          routes: [
            GoRoute(
              name: AppRoutes.newChat.name,
              path: AppRoutes.newChat.path,
              pageBuilder: (context, state) =>
                  PageTransitionHelper.buildSlideTransition(
                    child: ChatMessagesScreen(
                      chatId: null,
                      userId: state.uri.queryParameters[UrlParameters.userId],
                      chatsBloc: state.extra is ChatsBloc
                          ? state.extra! as ChatsBloc
                          : null,
                      isSendEnable: false,
                    ),
                    state: state,
                  ),
            ),
            GoRoute(
              name: AppRoutes.chatMessages.name,
              path: AppRoutes.chatMessages.path,
              pageBuilder: (context, state) =>
                  PageTransitionHelper.buildSlideTransition(
                    child: ChatMessagesScreen(
                      chatId: int.tryParse(
                        state.pathParameters[UrlParameters.chatId] ?? '',
                      ),
                      userId: null,
                      chatsBloc: state.extra is ChatsBloc
                          ? state.extra! as ChatsBloc
                          : null,
                      isSendEnable:
                          state.uri.queryParameters[UrlParameters
                              .isSendEnable] ==
                          'Papa',
                    ),
                    state: state,
                  ),
              routes: [
                GoRoute(
                  name: AppRoutes.eventsDialog.name,
                  path: AppRoutes.eventsDialog.path,
                  pageBuilder: (context, state) => BottomSheetPage(
                    builder: (context) => EventsDialog(
                      chatId: int.tryParse(
                        state.pathParameters[UrlParameters.chatId] ?? '',
                      ),
                      toUserId: state.uri.queryParameters[UrlParameters.userId],
                    ),
                    backgroundColor: const Color(0xfffafafa),
                    barrierColor: const Color(0xfffafafa),
                  ),
                  routes: [
                    GoRoute(
                      name: AppRoutes.createEventDialog.name,
                      path: AppRoutes.createEventDialog.path,
                      pageBuilder: (context, state) => BottomSheetPage(
                        builder: (context) =>
                            const CreateEventScreen(isDialog: true),
                        backgroundColor: const Color(0xfffafafa),
                        barrierColor: const Color(0xfffafafa),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          name: AppRoutes.userFilter.name,
          path: AppRoutes.userFilter.path,
          pageBuilder: (context, state) =>
              PageTransitionHelper.buildBottomSlideTransition(
                child: const UserFilterScreen(),
                state: state,
              ),
          // routes: [
          //   GoRoute(
          //     name: AppRoutes.reliabilityStatus.name,
          //     path: AppRoutes.reliabilityStatus.path,
          //     pageBuilder: (context, state) =>
          //         PageTransitionHelper.buildBottomSlideTransition(
          //           child: ReliabilityStatusView(
          //             initialModel: _extraConvertor(
          //               extra: state.extra,
          //               fromJson: ReliabilityStatusModel.fromJson,
          //             ),
          //           ),
          //           state: state,
          //         ),
          //   ),
          // ],
        ),
        GoRoute(
          name: AppRoutes.unhappyReason.name,
          path: AppRoutes.unhappyReason.path,
          pageBuilder: (context, state) {
            final modelTypeStr =
                state.uri.queryParameters[UrlParameters.modelType];
            var reasonModel = state.extra;
            if (modelTypeStr != null) {
              try {
                reasonModel = ModelType.values.byName(modelTypeStr);
              } catch (_) {}
            }
            return PageTransitionHelper.buildSlideTransition(
              child: UnhappyReasonPage(reasonModel: reasonModel),
              state: state,
            );
          },
        ),
        GoRoute(
          name: AppRoutes.pausedByReports.name,
          path: AppRoutes.pausedByReports.path,
          pageBuilder: (context, state) {
            return PageTransitionHelper.buildSlideTransition(
              child: const PausedByReportsPage(),
              state: state,
            );
          },
        ),
        GoRoute(
          name: AppRoutes.profile.name,
          path: AppRoutes.profile.path,
          pageBuilder: (context, state) =>
              PageTransitionHelper.buildFadeTransition(
                child: const ProfileScreen(),
                state: state,
              ),
          routes: [
            GoRoute(
              name: AppRoutes.subscriptionManage.name,
              path: AppRoutes.subscriptionManage.path,
              redirect: _subscriptionRedirect(
                '${AppRoutes.profile.path}${AppRoutes.subscription.path}',
              ),
              pageBuilder: (context, state) =>
                  PageTransitionHelper.buildFadeTransition(
                    child: const SubscriptionManagerScreen(),
                    state: state,
                  ),
              routes: [
                GoRoute(
                  name: AppRoutes.subscriptionChangePlans.name,
                  path: AppRoutes.subscriptionChangePlans.path,
                  pageBuilder: (context, state) =>
                      PageTransitionHelper.buildSlideTransition(
                        child: const ChangePlansView(),
                        state: state,
                      ),
                ),
                GoRoute(
                  name: AppRoutes.subscriptionAllPurchases.name,
                  path: AppRoutes.subscriptionAllPurchases.path,
                  pageBuilder: (context, state) =>
                      PageTransitionHelper.buildSlideTransition(
                        child: const AllPurchasesView(),
                        state: state,
                      ),
                ),
                GoRoute(
                  name: AppRoutes.subscriptionCancel.name,
                  path: AppRoutes.subscriptionCancel.path,
                  pageBuilder: (context, state) {
                    final managementUrl =
                        state.uri.queryParameters[UrlParameters.url];
                    return PageTransitionHelper.buildSlideTransition(
                      child: CancelSubscriptionScreen(
                        managementUrl: managementUrl,
                      ),
                      state: state,
                    );
                  },
                ),
              ],
            ),
            GoRoute(
              name: AppRoutes.subscription.name,
              path: AppRoutes.subscription.path,
              redirect: _subscriptionRedirect(
                '${AppRoutes.profile.path}${AppRoutes.subscriptionManage.path}',
                isPaid: false,
              ),
              pageBuilder: (context, state) {
                final preselect =
                    state.uri.queryParameters[UrlParameters.premiumPlus] ==
                    'Papa';
                return PageTransitionHelper.buildFadeTransition(
                  child: SubscriptionScreen(
                    preselectPremiumPlusLongest: preselect,
                  ),
                  state: state,
                );
              },
            ),
            GoRoute(
              name: AppRoutes.profilePoints.name,
              path: AppRoutes.profilePoints.path,
              redirect: _subscriptionRedirect(
                AppRoutes.profile.path,
                onlyPremiumPlus: true,
              ),
              pageBuilder: (context, state) =>
                  PageTransitionHelper.buildFadeTransition(
                    child: ProfilePointsScreen(
                      profileSummary: _extraConvertor(
                        extra: state.extra,
                        fromJson: ProfileSummaryModel.fromJson,
                      ),
                      userId: state.uri.queryParameters[UrlParameters.userId],
                    ),
                    state: state,
                  ),
            ),
            GoRoute(
              name: AppRoutes.editProfile.name,
              path: AppRoutes.editProfile.path,
              pageBuilder: (context, state) =>
                  PageTransitionHelper.buildFadeTransition(
                    child: const EditProfileScreen(),
                    state: state,
                  ),
            ),
            GoRoute(
              name: AppRoutes.settings.name,
              path: AppRoutes.settings.path,
              pageBuilder: (context, state) =>
                  PageTransitionHelper.buildFadeTransition(
                    child: const SettingsScreen(),
                    state: state,
                  ),
              routes: [
                GoRoute(
                  name: AppRoutes.helpCenter.name,
                  path: AppRoutes.helpCenter.path,
                  pageBuilder: (context, state) =>
                      PageTransitionHelper.buildFadeTransition(
                        child: const HelpCenterScreen(),
                        state: state,
                      ),
                  routes: [
                    GoRoute(
                      name: AppRoutes.helperTutorial.name,
                      path: AppRoutes.helperTutorial.path,
                      pageBuilder: (context, state) =>
                          PageTransitionHelper.buildFadeTransition(
                            child: const TutorialScreen(
                              finishRoutes: AppRoutes.helpCenter,
                            ),
                            state: state,
                          ),
                    ),
                    GoRoute(
                      name: AppRoutes.faq.name,
                      path: AppRoutes.faq.path,
                      pageBuilder: (context, state) =>
                          PageTransitionHelper.buildFadeTransition(
                            child: const FAQScreen(),
                            state: state,
                          ),
                    ),
                    GoRoute(
                      name: AppRoutes.contactUs.name,
                      path: AppRoutes.contactUs.path,
                      pageBuilder: (context, state) =>
                          PageTransitionHelper.buildFadeTransition(
                            child: const ContactUsScreen(),
                            state: state,
                          ),
                    ),
                  ],
                ),
                GoRoute(
                  name: AppRoutes.vouch.name,
                  path: AppRoutes.vouch.path,
                  pageBuilder: (context, state) =>
                      PageTransitionHelper.buildFadeTransition(
                        child: const VouchScreen(),
                        state: state,
                      ),
                ),
                GoRoute(
                  name: AppRoutes.referral.name,
                  path: AppRoutes.referral.path,
                  pageBuilder: (context, state) =>
                      PageTransitionHelper.buildFadeTransition(
                        child: const ReferralScreen(),
                        state: state,
                      ),
                  routes: [
                    GoRoute(
                      name: AppRoutes.referralRanking.name,
                      path: AppRoutes.referralRanking.path,
                      pageBuilder: (context, state) =>
                          PageTransitionHelper.buildFadeTransition(
                            child: const ReferralRankingScreen(),
                            state: state,
                          ),
                    ),
                  ],
                ),
              ],
            ),
            GoRoute(
              name: AppRoutes.events.name,
              path: AppRoutes.events.path,
              pageBuilder: (context, state) =>
                  PageTransitionHelper.buildFadeTransition(
                    child: const EventsScreen(),
                    state: state,
                  ),
              routes: [
                GoRoute(
                  name: AppRoutes.createEvent.name,
                  path: AppRoutes.createEvent.path,
                  pageBuilder: (context, state) =>
                      PageTransitionHelper.buildFadeTransition(
                        child: const CreateEventScreen(),
                        state: state,
                      ),
                ),
                GoRoute(
                  name: AppRoutes.editEvent.name,
                  path: AppRoutes.editEvent.path,
                  pageBuilder: (context, state) =>
                      PageTransitionHelper.buildFadeTransition(
                        child: CreateEventScreen(
                          eventId: int.tryParse(
                            state.pathParameters[UrlParameters.eventId] ?? '',
                          ),
                          event: _extraConvertor<EventModel>(
                            extra: state.extra,
                            fromJson: EventModel.fromJson,
                          ),
                        ),
                        state: state,
                      ),
                ),
              ],
            ),
            GoRoute(
              name: AppRoutes.profileDetails.name,
              path: AppRoutes.profileDetails.path,
              pageBuilder: (context, state) {
                final userId = state.pathParameters[UrlParameters.userId];
                if (userId == null) {
                  return const MaterialPage(child: ErrorScreen());
                }
                return PageTransitionHelper.buildSlideTransition(
                  child: ProfileDetailsScreen(
                    profileId: userId,
                    title: context.l10n.profile,
                  ),
                  state: state,
                );
              },
            ),
          ],
        ),
      ],
    ),
  ],
);

T? _extraConvertor<T>({
  required dynamic extra,
  required T Function(Map<String, dynamic> data) fromJson,
}) {
  if (extra is T) {
    return extra;
  }
  if (extra is Map<String, dynamic>) {
    final data = extra;

    try {
      return fromJson(data);
    } catch (_) {
      return null;
    }
  }
  return null;
}
