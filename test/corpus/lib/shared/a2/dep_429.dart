import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class ResendCodeWidget extends StatelessWidget {
  const ResendCodeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<PhoneNumberBloc, PhoneNumberState, int>(
      selector: (state) => state.remainingSeconds,
      builder: (context, time) {
        final seconds = time.clamp(0, 59).toString().padLeft(2, '0');

        return GestureDetector(
          onTap: () {
            if (time <= 0) {
              context.read<PhoneNumberBloc>().add(
                    // ignore: lines_longer_than_80_chars
                    const PhoneNumberEvent.phoneNumberSubmitted(),
                  );
            }
          },
          child: Text(
            time <= 0
                ? context.l10n.requestANewOne
                : context.l10n.requestANewOneIn(seconds),
            style: TextStyles.font11w400Height2Spacing03W.copyWith(
              color: newappcolor,
            ),
          ),
        );
      },
    );
  }
}
