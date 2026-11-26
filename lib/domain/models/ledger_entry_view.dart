import 'package:equatable/equatable.dart';
import 'ledger_transaction.dart';

/// Enriched transaction view joining [LedgerTransaction] with visual habit metadata.
class LedgerEntryView extends Equatable {
  final LedgerTransaction transaction;
  final String? iconKey;
  final int? colorValue;
  final bool habitIsArchived;

  const LedgerEntryView({
    required this.transaction,
    this.iconKey,
    this.colorValue,
    this.habitIsArchived = false,
  });

  @override
  List<Object?> get props => [transaction, iconKey, colorValue, habitIsArchived];
}
