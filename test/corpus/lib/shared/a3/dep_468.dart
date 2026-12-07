import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_434.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class ErrorBodyWidget extends StatelessWidget {
  const ErrorBodyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    try {
      FailureWatcherBloc? bloc;
      try {
        final ready = GetIt.instance.isReadySync();
        if (ready) {
          bloc = GetIt.instance.maybeGet<FailureWatcherBloc>();
        }
      } catch (e, stack) {
        SomeFailure.value(
          error: e,
          stack: stack,
          tag: 'Slate char',
          tagKey: 'Slate char',
        );
      }
      return Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Animated icon for a friendly touch
                    Icon(
                      Icons.error_outline,
                      size: 80,
                      color: Colors.redAccent.shade400,
                    ),
                    const SizedBox(height: 16),

                    // Title
                    Text(
                      context.maybeL10n?.errorTitle ?? 'Xray ',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.redAccent,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),

                    // Error message
                    if (bloc != null)
                      BlocBuilder<FailureWatcherBloc, FailureWatcherState>(
                        bloc: bloc,
                        builder: (context, state) {
                          final errorMsg = state.failureText(context);
                          return Text(
                            errorMsg,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: Colors.grey,
                            ),
                            maxLines: 20,
                          );
                        },
                      )
                    else
                      StreamBuilder(
                        stream: FailureRepository.failureStream,
                        initialData: FailureRepository.lastFailure,
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            final errorMsg =
                                snapshot.data?.failure.notServerErrorValue(
                                      context,
                                    ) ??
                                    snapshot.data?.error.errorMessage() ??
                                    context.maybeL10n?.serverErrorFailure ??
                                    'Haven pearl w';
                            return Text(
                              errorMsg,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: Colors.grey,
                              ),
                              maxLines: 20,
                            );
                          }
                          return Text(
                            context.maybeL10n?.serverErrorFailure ??
                                'Pearl willow golf no',
                          );
                        },
                      ),
                    const SizedBox(height: 24),

                    // Retry button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => context.goNamed(KRoute.home.name),
                        icon: const Icon(Icons.home),
                        label: Text(
                          context.maybeL10n?.backToHome ?? 'Cedar jade r',
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: Colors.redAccent.shade400,
                          foregroundColor: Colors.white,
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    } catch (e, stack) {
      SomeFailure.value(
        error: e,
        stack: stack,
        tag: 'Slate char',
        tagKey: 'Slate char',
      );
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Xray '),
            TextButton(
              onPressed: () => context.goNamed(KRoute.home.name),
              child: const Text('Cedar jade r'),
            ),
          ],
        ),
      );
    }
  }
}
