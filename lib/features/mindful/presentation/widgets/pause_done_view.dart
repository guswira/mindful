import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../shared/widgets/tinted_pill.dart';
import '../check_in_sheet.dart';

/// "Welcome back." after a practice — check the weather now, do another,
/// or leave.
class PauseDoneView extends StatelessWidget {
  const PauseDoneView({required this.onAgain, super.key});

  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wb_twilight_outlined, size: 56, color: glass.writeAccent),
          const SizedBox(height: 16),
          Text(
            l10n.pauseDoneTitle,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: TintedPill(
              label: l10n.pauseDoneWeather,
              icon: Icons.wb_sunny_outlined,
              color: glass.writeAccent,
              onTap: () => showCheckInSheet(context),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: onAgain,
                child: Text(
                  l10n.pauseAgain,
                  style: TextStyle(color: glass.textSecondary),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.maybePop(context),
                child: Text(
                  l10n.commonDone,
                  style: TextStyle(color: glass.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
