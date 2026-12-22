import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';

/// Keep touches and accessibility actions out of the timed routes.
class ProfileRun extends StatelessWidget {
  const ProfileRun({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: AbsorbPointer(child: child));
}

/// Replace the app when timing ends so the run cannot enter an unrelated flow.
class ProfileResults extends StatelessWidget {
  const ProfileResults(this.lines, {super.key});
  final List<String> lines;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: NimbusTheme.build(false),
    home: Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const InkText('NIMBUS / PROFILE', size: 24),
            const SizedBox(height: 8),
            const InkText('Run complete. You can close this app.', bold: false),
            const SizedBox(height: 16),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkText(line, height: 1.3),
              ),
          ],
        ),
      ),
    ),
  );
}
