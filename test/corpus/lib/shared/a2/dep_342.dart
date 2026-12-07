import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dep_280.dart';
import 'dep_332.dart';
import 'dep_343.dart';
import 'dep_344.dart';
import 'dep_329.dart';
import 'dep_319.dart';
import 'dep_307.dart';
import 'dep_331.dart';

class CreateEventBody extends StatelessWidget {
  const CreateEventBody({super.key, this.isDialog = false, this.barButtons});
  final bool isDialog;
  final List<Widget>? barButtons;

  @override
  Widget build(BuildContext context) {
    return CreateEventBlocListener(
      child: BlocConsumer<CreateEventBloc, CreateEventState>(
        listener: (context, state) {
          if (state.status == CreateEventStatus.success ||
              state.status == CreateEventStatus.unmodified) {
            context.dialog.showSuccessDialog(
              title: context.l10n.eventCreatedTitle,
              description: context.l10n.eventCreatedDescription,
              onClose: () {
                if (context.canPop()) {
                  context.pop(state.initEvent);
                  if (state.isShareSubmit && state.initEvent != null) {
                    context.pop([state.initEvent!]);
                  }
                } else {
                  context.goNamed(AppRoutes.events.name);
                }
              },
            );
          }
        },
        listenWhen: (previous, current) => previous.status != current.status,
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.loadingStatus != current.loadingStatus,
        builder: (context, state) {
          if (state.loadingStatus.isLoading) {
            return const AppLoadingIndicator();
          }
          return Padding(
            padding: EdgeInsets.only(
              left: 16.w,
              right: 16.w,
              top: isDialog ? 24.h : 16.h,
              bottom: isDialog ? 24.h : 16.h,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isDialog) ...[
                  Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: backgroundlight,
                        borderRadius: BorderRadius.circular(999.r),
                      ),
                      child: SizedBox(height: 5.h, width: 81.w),
                    ),
                  ),
                  SizedBox(height: 4.h),
                ],
                if (barButtons != null) Row(children: barButtons!),
                Flexible(child: CreateEventForm(state: state)),
                SizedBox(height: 8.h),
                SendingTextWidget(
                  failure: state.failure,
                  sendingText: context.l10n.sending,
                  successText: context.l10n.eventUnmodified,
                  showSuccessText: state.status == CreateEventStatus.unmodified,
                  showSendingText: state.status == CreateEventStatus.sending,
                ),
                SizedBox(height: 8.h),
                if (isDialog) ...[
                  AppButton(
                    text: context.l10n.shareEvent,
                    onPressed: () {
                      context.read<CreateEventBloc>().add(
                            const CreateEventEvent.submit(isShare: true),
                          );
                    },
                    isLoading: state.isShareSubmit && state.status.isSending,
                    enable: !state.loadingStatus.isLoading,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
