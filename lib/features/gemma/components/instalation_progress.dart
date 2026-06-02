import 'package:flutter/material.dart';
import 'package:signals/signals_hooks.dart';
import 'package:snap_cards/features/gemma/signals.dart';

class InstalationProgress extends SignalStatefulWidget {
  const InstalationProgress({super.key});

  @override
  State<InstalationProgress> createState() =>
      _InstalationProgressState();
}

class _InstalationProgressState extends State<InstalationProgress> {
  late final FlutterComputed<double> progressWidth;

  @override
  void initState() {
    super.initState();
    progressWidth = computed(() {
      final width = MediaQuery.of(context).size.width;
      final progress = instalationProgress.value;
      return width * ((progress + 10) / 100);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SignalBuilder(
      builder: (_) {
        if (gemmaInstalled.value) {
          return SizedBox(height: 40);
        }
        return Column(
          mainAxisAlignment: .center,
          children: [
            Text('Model Installing'),
            Padding(
              padding: .symmetric(horizontal: 20),

              child: Container(
                alignment: .center,
                width: progressWidth.value,
                height: 25,
                decoration: BoxDecoration(
                  color: Colors.purpleAccent.withAlpha(50),
                  border: Border.all(color: Colors.purpleAccent),
                  borderRadius: const BorderRadius.all(
                    Radius.circular(5),
                  ),
                ),
                child: Text("${instalationProgress.value}%"),
              ),
            ),
          ],
        );
      },
    );
  }
}
