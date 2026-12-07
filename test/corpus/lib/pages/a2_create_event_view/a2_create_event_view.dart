import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../shared/a2/dep_280.dart';
import '../../shared/a2/dep_332.dart';
import '../../shared/a2/dep_339.dart';
import '../../shared/a2/dep_342.dart';
import '../../shared/a2/dep_345.dart';
import '../../shared/a2/dep_312.dart';
import '../../shared/a2/dep_330.dart';
import '../../shared/a2/dep_313.dart';

class CreateEventScreen extends StatelessWidget {
  const CreateEventScreen({
    super.key,
    this.eventId,
    this.event,
    this.isDialog = false,
  });
  final int? eventId;
  final EventModel? event;
  final bool isDialog;

  @override
  Widget build(BuildContext context) {
    final barButtons = [
      BlocSelector<CreateEventBloc, CreateEventState, bool>(
        selector: (state) => state.status.isSending,
        builder: (context, isLoading) {
          return ActionBarButton(
            onPressed: isLoading
                ? null
                : () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.goNamed(AppRoutes.events.name);
                    }
                  },
            text: context.l10n.cancel,
          );
        },
      ),
      Expanded(
        child: AppText(
          context.l10n.createEvent,
          style: TextStyles.font22w500,
          textColor: appColorBlack,
          textAlign: TextAlign.center,
        ),
      ),
      BlocBuilder<NetworkCubit, NetworkState>(
        builder: (context, networkState) {
          return BlocSelector<CreateEventBloc, CreateEventState, bool?>(
            selector: (state) => (networkState.status.isOffline ||
                    state.loadingStatus.isLoading ||
                    (state.status.isSending && state.isShareSubmit))
                ? null
                : state.status.isSending,
            builder: (context, isLoading) => Opacity(
              opacity: isLoading == null ? 0 : 1,
              child: ActionBarButton(
                isLoading: isLoading ?? false,
                onPressed: isLoading == null
                    ? null
                    : () {
                        context.read<CreateEventBloc>().add(
                              const CreateEventEvent.submit(),
                            );
                        context.read<LocationAutocompleteBloc>().add(
                              // ignore: lines_longer_than_80_chars
                              const LocationAutocompleteEvent.checkValidation(),
                            );
                      },
                text: context.l10n.done,
              ),
            ),
          );
        },
      ),
    ];
    return CreateEventBlocProvider(
      eventId: eventId,
      event: event,
      child: isDialog
          ? SafeArea(
              child: Padding(
                padding: EdgeInsetsGeometry.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: CreateEventBody(isDialog: true, barButtons: barButtons),
              ),
            )
          : AppScaffold(
              appBar: CustomAppBar(
                path: null,
                padding: EdgeInsets.zero,
                children: barButtons,
              ),
              body: const CreateEventBody(),
            ),
    );
  }
}
