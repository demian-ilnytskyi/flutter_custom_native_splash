// Preserve compatibility with Flutter < 3.47 (pre-material_ui split).
// ignore: deprecated_member_use, migrate_design_widgets
import 'package:flutter/material.dart';
import 'package:flutter_custom_native_splash/flutter_custom_native_splash.dart';

class SplashDemoPage extends StatefulWidget {
  const SplashDemoPage({super.key});

  @override
  State<SplashDemoPage> createState() => _SplashDemoPageState();
}

class _SplashDemoPageState extends State<SplashDemoPage> {
  String _status = 'Native splash completed after first frame.';

  Future<void> _sendProgress(int value) async {
    setState(() {
      _status = 'Sent setProgress($value) to native channel.';
    });
    FlutterCustomNativeSplash.setProgress(value);
  }

  Future<void> _hideSplash() async {
    setState(() {
      _status = 'Sent hideSplash to native channel.';
    });
    FlutterCustomNativeSplash.hide();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom Native Splash Example')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: ValueListenableBuilder<int>(
          valueListenable: FlutterCustomNativeSplash.percent,
          builder: (context, progress, _) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Channel: ${FlutterCustomNativeSplash.channelName}',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  '$progress%',
                  style: Theme.of(context).textTheme.displaySmall,
                  textAlign: TextAlign.center,
                ),
                Slider(
                  value: progress.toDouble(),
                  max: 100,
                  divisions: 20,
                  label: '$progress%',
                  onChanged: (value) => _sendProgress(value.round()),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => _sendProgress(50),
                  child: const Text('Set Progress 50%'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _hideSplash,
                  child: const Text('Hide Native Splash'),
                ),
                const SizedBox(height: 24),
                Text(
                  _status,
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
