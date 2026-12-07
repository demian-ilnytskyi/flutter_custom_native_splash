import 'package:flutter/widgets.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class EventsCreateButtonContainer extends StatelessWidget {
  const EventsCreateButtonContainer({
    required this.button,
    required this.hasExpiredEvents,
    super.key,
  });
  final Widget button;
  final bool hasExpiredEvents;

  @override
  Widget build(BuildContext context) {
    if (hasExpiredEvents) {
      return Column(
        spacing: 8.h,
        children: [
          AppText(
            context.l10n.eventExpiredError,
            style: TextStyles.font14w400,
            textColor: red,
          ),
          button,
        ],
      );
    }
    return button;
  }
}
