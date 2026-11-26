import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/ledger_transaction.dart';
import '../../state/ledger_providers.dart';
import '../utils/duration_formatter.dart';

/// Displays a confirmation snackbar with a one-tap Undo action after logging.
void showLoggedTransactionSnackBar(
  BuildContext context,
  WidgetRef ref,
  LedgerTransaction tx,
) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;

  final delta = DurationFormatter.formatSigned(tx.balanceDeltaSeconds);
  final actionLabel = tx.type == TransactionType.earn ? 'Earned' : 'Spent';

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          '$actionLabel ${tx.habitNameSnapshot} ($delta)',
        ),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            ref.read(loggingControllerProvider.notifier).undoTransaction(tx.id);
          },
        ),
      ),
    );
}
