import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../scan/data/scan_models.dart';

/// merchant.txn_success — confirmation with a receipt summary card.
class TxnSuccessScreen extends StatelessWidget {
  const TxnSuccessScreen({super.key, required this.receipt});

  final TxnReceipt receipt;

  @override
  Widget build(BuildContext context) {
    final peso = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 0);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, color: AppColors.success, size: 56),
              ),
              const SizedBox(height: 20),
              Text(
                receipt.idempotent ? 'Already recorded' : 'Transaction recorded',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                '+${receipt.pointsEarned} ${receipt.pointsEarned == 1 ? 'point' : 'points'} awarded',
                style: const TextStyle(color: AppColors.brandDark, fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 28),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _row('Member', receipt.memberName ?? '—'),
                    if (receipt.accountNo != null) _row('Account', receipt.accountNo!),
                    if (receipt.privilege != null) _row('Privilege', receipt.privilege!),
                    _row('Amount', peso.format(receipt.totalAmount)),
                    _row('Points', '+${receipt.pointsEarned}'),
                    if (receipt.store != null) _row('Store', receipt.store!),
                    if (receipt.staffName != null) _row('Recorded by', receipt.staffName!),
                    _row('Reference', '#${receipt.id}'),
                    if (receipt.dateClaimed != null) _row('When', _fmtDate(receipt.dateClaimed!), last: true),
                  ],
                ),
              ),

              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => context.go('/scan'),
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
                  label: const Text('Scan next member'),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => context.go('/today'),
                child: const Text('View today’s activity'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _fmtDate(String raw) {
    final dt = DateTime.tryParse(raw);
    if (dt == null) return raw;
    return DateFormat('MMM d, y · h:mm a').format(dt);
  }

  Widget _row(String label, String value, {bool last = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
