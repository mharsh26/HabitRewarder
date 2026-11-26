import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/models/ledger_entry_view.dart';
import '../domain/models/ledger_transaction.dart';
import 'database_providers.dart';

class LedgerFilter extends Equatable {
  final TransactionType? typeFilter;
  final String? habitIdFilter;
  final bool includeUndone;

  const LedgerFilter({
    this.typeFilter,
    this.habitIdFilter,
    this.includeUndone = true,
  });

  LedgerFilter copyWith({
    TransactionType? typeFilter,
    bool clearTypeFilter = false,
    String? habitIdFilter,
    bool clearHabitIdFilter = false,
    bool? includeUndone,
  }) {
    return LedgerFilter(
      typeFilter: clearTypeFilter ? null : (typeFilter ?? this.typeFilter),
      habitIdFilter:
          clearHabitIdFilter ? null : (habitIdFilter ?? this.habitIdFilter),
      includeUndone: includeUndone ?? this.includeUndone,
    );
  }

  @override
  List<Object?> get props => [typeFilter, habitIdFilter, includeUndone];
}

final ledgerFilterProvider =
    NotifierProvider<LedgerFilterNotifier, LedgerFilter>(
  LedgerFilterNotifier.new,
);

class LedgerFilterNotifier extends Notifier<LedgerFilter> {
  @override
  LedgerFilter build() => const LedgerFilter();

  void setTypeFilter(TransactionType? type) {
    state = state.copyWith(
      typeFilter: type,
      clearTypeFilter: type == null,
    );
  }

  void setIncludeUndone(bool includeUndone) {
    state = state.copyWith(includeUndone: includeUndone);
  }

  void clearFilters() {
    state = const LedgerFilter();
  }
}

final ledgerHistoryProvider =
    StreamProvider.autoDispose<List<LedgerEntryView>>((ref) {
  final filter = ref.watch(ledgerFilterProvider);
  return ref.watch(ledgerRepositoryProvider).watchTransactions(
        typeFilter: filter.typeFilter,
        habitIdFilter: filter.habitIdFilter,
        includeUndone: filter.includeUndone,
      );
});

final loggingControllerProvider =
    AsyncNotifierProvider<LoggingController, void>(LoggingController.new);

class LoggingController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<LedgerTransaction?> logGoodHabit({
    required String goodHabitId,
    required int loggedSeconds,
    DateTime? occurredAt,
    String? note,
  }) async {
    state = const AsyncLoading();
    LedgerTransaction? result;
    state = await AsyncValue.guard(() async {
      result = await ref.read(ledgerRepositoryProvider).logGoodHabit(
            goodHabitId: goodHabitId,
            loggedSeconds: loggedSeconds,
            occurredAt: occurredAt,
            note: note,
          );
    });
    return result;
  }

  Future<LedgerTransaction?> logRewardHabit({
    required String rewardHabitId,
    required int loggedSeconds,
    DateTime? occurredAt,
    String? note,
  }) async {
    state = const AsyncLoading();
    LedgerTransaction? result;
    state = await AsyncValue.guard(() async {
      result = await ref.read(ledgerRepositoryProvider).logRewardHabit(
            rewardHabitId: rewardHabitId,
            loggedSeconds: loggedSeconds,
            occurredAt: occurredAt,
            note: note,
          );
    });
    return result;
  }

  Future<LedgerTransaction?> undoTransaction(String transactionId) async {
    state = const AsyncLoading();
    LedgerTransaction? result;
    state = await AsyncValue.guard(() async {
      result = await ref
          .read(ledgerRepositoryProvider)
          .undoTransaction(transactionId);
    });
    return result;
  }
}
