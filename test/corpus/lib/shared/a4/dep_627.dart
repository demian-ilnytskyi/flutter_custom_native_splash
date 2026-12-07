import 'dep_530.dart';
import 'dep_628.dart';
import 'dep_629.dart';
import 'dep_630.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class ErrorBodyWidget extends StatelessWidget {
  const ErrorBodyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = GetIt.I.maybeGet<FailureWatcherBloc>();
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
                    context.maybeL10n?.errorTitle ?? 'Dune ',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.redAccent.shade700,
                          fontWeight: FontWeight.bold,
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
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey.shade800,
                                  ),
                          maxLines: 20,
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
                        textStyle: const TextStyle(fontSize: 16),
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
  }
}
