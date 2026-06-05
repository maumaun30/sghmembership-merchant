import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../scan/data/scan_models.dart';
import '../../scan/data/scan_repository.dart';

/// merchant.txn_entry — member card on top, numeric keypad, live points
/// preview, and a privilege selector. Confirm POSTs the transaction.
class TxnEntryScreen extends ConsumerStatefulWidget {
  const TxnEntryScreen({super.key, required this.scan});

  final ScanResult scan;

  @override
  ConsumerState<TxnEntryScreen> createState() => _TxnEntryScreenState();
}

class _TxnEntryScreenState extends ConsumerState<TxnEntryScreen> {
  /// Amount kept as a string of digits in centavos-free pesos (no decimals for
  /// simplicity — points are computed on the whole-peso amount server-side).
  String _amount = '';
  ScanPrivilege? _privilege;
  bool _submitting = false;

  /// Stable idempotency key for the lifetime of this entry — retries reuse it.
  final String _idemKey = const Uuid().v4();

  final _peso = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    // Preselect: claim token has a fixed privilege; otherwise first available.
    final s = widget.scan;
    if (s.isClaim) {
      _privilege = s.claimPrivilege;
    } else if (s.privileges.isNotEmpty) {
      _privilege = s.privileges.first;
    }
  }

  double get _amountValue => double.tryParse(_amount) ?? 0;

  int get _previewPoints {
    final every = widget.scan.member.everySpent;
    if (every <= 0) return 0;
    return (_amountValue ~/ every);
  }

  void _tap(String key) {
    setState(() {
      if (key == 'del') {
        if (_amount.isNotEmpty) _amount = _amount.substring(0, _amount.length - 1);
      } else {
        if (_amount.length >= 7) return; // cap at ₱9,999,999
        if (_amount.isEmpty && key == '0') return; // no leading zero
        _amount += key;
      }
    });
  }

  Future<void> _confirm() async {
    if (_amountValue <= 0 || _privilege == null || _submitting) return;
    setState(() => _submitting = true);
    try {
      final receipt = await ref.read(scanRepositoryProvider).recordTransaction(
            memberId: widget.scan.member.id,
            memberLopId: _privilege!.id,
            amount: _amountValue,
            idempotencyKey: _idemKey,
          );
      // Refresh the Today KPI strip.
      ref.invalidate(todayStatsProvider);
      if (!mounted) return;
      context.pushReplacement('/txn/success', extra: receipt);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(
            backgroundColor: AppColors.danger,
            content: Text(e.message),
            behavior: SnackBarBehavior.floating,
          ),);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.scan.member;
    final canConfirm = _amountValue > 0 && _privilege != null && !_submitting;

    return Scaffold(
      appBar: AppBar(title: const Text('New transaction')),
      body: Column(
        children: [
          _MemberCard(member: m, peso: _peso),

          // Amount + preview.
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _amount.isEmpty ? '₱0' : _peso.format(_amountValue),
                  style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, letterSpacing: -1),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.brand.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '+$_previewPoints ${_previewPoints == 1 ? 'point' : 'points'}'
                    '  ·  ₱${m.everySpent} = 1 pt',
                    style: const TextStyle(
                        color: AppColors.brandDark, fontWeight: FontWeight.w700, fontSize: 13,),
                  ),
                ),
              ],
            ),
          ),

          _PrivilegeSelector(
            scan: widget.scan,
            selected: _privilege,
            onSelect: (p) => setState(() => _privilege = p),
          ),

          _Keypad(onTap: _tap),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: canConfirm ? _confirm : null,
                child: _submitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                      )
                    : Text(_amountValue > 0
                        ? 'Confirm ${_peso.format(_amountValue)}'
                        : 'Enter an amount',),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.member, required this.peso});
  final ScannedMember member;
  final NumberFormat peso;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.slate900, AppColors.slate700],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white.withValues(alpha: 0.12),
            child: Text(
              member.name.isNotEmpty ? member.name[0].toUpperCase() : '?',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(member.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16,),),
                const SizedBox(height: 2),
                Text(
                  [if (member.tier != null) member.tier, if (member.accountNo != null) member.accountNo]
                      .join(' · '),
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${member.points}',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20,),),
              Text('points', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrivilegeSelector extends StatelessWidget {
  const _PrivilegeSelector({required this.scan, required this.selected, required this.onSelect});
  final ScanResult scan;
  final ScanPrivilege? selected;
  final ValueChanged<ScanPrivilege> onSelect;

  @override
  Widget build(BuildContext context) {
    // Claim tokens are bound to a single privilege — show it read-only.
    if (scan.isClaim) {
      final p = scan.claimPrivilege;
      if (p == null) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
        child: Row(
          children: [
            const Icon(Icons.local_activity_rounded, size: 18, color: AppColors.brand),
            const SizedBox(width: 8),
            Expanded(child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
      );
    }

    if (scan.privileges.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: scan.privileges.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final p = scan.privileges[i];
          final on = p.id == selected?.id;
          return ChoiceChip(
            label: Text(p.name, overflow: TextOverflow.ellipsis),
            selected: on,
            onSelected: (_) => onSelect(p),
            selectedColor: AppColors.brand.withValues(alpha: 0.15),
            labelStyle: TextStyle(
              color: on ? AppColors.brandDark : AppColors.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            side: BorderSide(color: on ? AppColors.brand : AppColors.border),
          );
        },
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onTap});
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', 'del'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 2.1,
        children: keys.map((k) {
          if (k.isEmpty) return const SizedBox.shrink();
          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onTap(k),
            child: Center(
              child: k == 'del'
                  ? const Icon(Icons.backspace_outlined, size: 22)
                  : Text(k, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600)),
            ),
          );
        }).toList(),
      ),
    );
  }
}
