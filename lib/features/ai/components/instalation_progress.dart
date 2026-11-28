import 'package:flutter/material.dart';
import 'package:signals/signals_hooks.dart';
import 'package:snap_cards/features/ai/signals.dart';
import 'package:snap_cards/shared/decoration.dart';

class InstalationProgress extends SignalStatefulWidget {
  const InstalationProgress({super.key});

  @override
  State<InstalationProgress> createState() =>
      _InstalationProgressState();
}

class _InstalationProgressState extends State<InstalationProgress> {
  @override
  Widget build(BuildContext context) {
    return SignalBuilder(
      builder: (_) {
        if (gemmaInstalled.value) {
          return const SizedBox(height: 40);
        }

        final error = gemmaInstallError.value;
        if (error != null) {
          return Padding(
            padding: .symmetric(horizontal: 20),
            child: Text(
              'Install failed: $error',
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          );
        }

        final maxWidth = (MediaQuery.of(context).size.width - 40)
            .clamp(0.0, double.infinity);
        final progress = instalationProgress.value;
        const minBarWidth = 64.0;
        final barWidth = (maxWidth * progress / 100).clamp(
          minBarWidth.clamp(0.0, maxWidth),
          maxWidth,
        );

        return Column(
          mainAxisAlignment: .center,
          children: [
            const Text('Model Installing'),
            Padding(
              padding: .symmetric(horizontal: 20),
              child: Container(
                alignment: .center,
                width: barWidth,
                height: 25,
                decoration: decoration(Colors.purpleAccent),
                child: Text('$progress%'),
              ),
            ),
          ],
        );
      },
    );
  }
}
