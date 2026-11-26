import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/utils/duration_formatter.dart';
import '../../../domain/models/daily_summary.dart';

/// Displays the unified Reward Balance with explicit green fill when positive
/// and red fill + warning banner when negative.
class RewardBalanceCard extends StatelessWidget {
  final int balanceSeconds;
  final DailySummary todaySummary;

  const RewardBalanceCard({
    super.key,
    required this.balanceSeconds,
    required this.todaySummary,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isNegative = balanceSeconds < 0;
    final isPositive = balanceSeconds > 0;

    final Color fillColor;
    final String statusLabel;
    final IconData statusIcon;

    if (isNegative) {
      fillColor = AppTheme.negativeRedFill;
      statusLabel = 'NEGATIVE BALANCE';
      statusIcon = Icons.warning_amber_rounded;
    } else if (isPositive) {
      fillColor = AppTheme.positiveGreenFill;
      statusLabel = 'POSITIVE BALANCE';
      statusIcon = Icons.verified_rounded;
    } else {
      fillColor = AppTheme.zeroBalanceFill;
      statusLabel = 'BALANCED (0s)';
      statusIcon = Icons.balance_rounded;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(statusIcon, color: Colors.white, size: 18),
              const SizedBox(width: 6),
              Text(
                statusLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            DurationFormatter.formatSigned(
              balanceSeconds,
              includePlusForPositive: isPositive,
            ),
            style: theme.textTheme.displaySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              _SummaryChip(
                label:
                    'Today Earned: +${DurationFormatter.formatUnsigned(todaySummary.earnedSeconds)}',
              ),
              _SummaryChip(
                label:
                    'Today Spent: -${DurationFormatter.formatUnsigned(todaySummary.spentSeconds)}',
              ),
            ],
          ),
          if (isNegative) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.negativeRedBanner,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.priority_high_rounded, color: Colors.white),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your reward balance is negative! Complete Good Habits to bring your balance back to positive.',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;

  const _SummaryChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
