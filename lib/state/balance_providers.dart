import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/models/daily_summary.dart';
import 'database_providers.dart';

/// Streams the unified Reward Balance in integer seconds (negative when in overdraft).
final rewardBalanceSecondsProvider = StreamProvider<int>((ref) {
  return ref.watch(ledgerRepositoryProvider).watchRewardBalanceSeconds();
});

/// Streams earned and spent reward seconds for the current local calendar day.
final todaySummaryProvider = StreamProvider<DailySummary>((ref) {
  return ref.watch(ledgerRepositoryProvider).watchDailySummary(DateTime.now());
});
