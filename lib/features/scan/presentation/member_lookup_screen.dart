import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/async_states.dart';
import '../data/scan_models.dart';
import '../data/scan_repository.dart';

/// merchant.member_lookup — manual fallback when a QR won't scan. Search by
/// name, account number, contact, or email; tap a result to load the txn entry.
class MemberLookupScreen extends ConsumerStatefulWidget {
  const MemberLookupScreen({super.key});

  @override
  ConsumerState<MemberLookupScreen> createState() => _MemberLookupScreenState();
}

class _MemberLookupScreenState extends ConsumerState<MemberLookupScreen> {
  final _ctrl = TextEditingController();
  Timer? _debounce;

  String _query = '';
  bool _loading = false;
  String? _error;
  List<MemberSearchResult> _results = const [];
  int? _resolvingId; // member whose context is being fetched after a tap

  @override
  void dispose() {
    _ctrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(value.trim()));
  }

  Future<void> _search(String term) async {
    setState(() {
      _query = term;
      _error = null;
    });
    if (term.length < 2) {
      setState(() {
        _results = const [];
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);
    try {
      final rows = await ref.read(scanRepositoryProvider).searchMembers(term);
      if (!mounted || term != _query) return; // a newer query superseded this one
      setState(() => _results = rows);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _select(MemberSearchResult m) async {
    if (_resolvingId != null) return;
    if (!m.hasCard) {
      _toast('This member has no active membership card.');
      return;
    }
    setState(() => _resolvingId = m.id);
    try {
      final ctx = await ref.read(scanRepositoryProvider).memberContext(m.id);
      if (!mounted) return;
      await context.push('/txn', extra: ctx);
    } on ApiException catch (e) {
      if (mounted) _toast(e.message);
    } finally {
      if (mounted) setState(() => _resolvingId = null);
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        backgroundColor: AppColors.danger,
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Find member')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _ctrl,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              onSubmitted: (v) => _search(v.trim()),
              decoration: InputDecoration(
                hintText: 'Name, account no., phone, or email',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () {
                          _ctrl.clear();
                          _search('');
                        },
                      ),
              ),
            ),
          ),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    if (_error != null) {
      return ErrorRetry(message: _error!, onRetry: () => _search(_query));
    }
    if (_loading && _results.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_query.length < 2) {
      return const EmptyState(
        icon: Icons.person_search_rounded,
        message: 'Search for a member',
        subtitle: 'Type at least 2 characters to begin.',
      );
    }
    if (_results.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        message: 'No members found',
        subtitle: 'Nothing matched “$_query”.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: _results.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _MemberTile(
        member: _results[i],
        resolving: _resolvingId == _results[i].id,
        onTap: () => _select(_results[i]),
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.member, required this.resolving, required this.onTap});
  final MemberSearchResult member;
  final bool resolving;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      if (member.tier != null) member.tier!,
      if (member.accountNo != null && member.accountNo!.isNotEmpty) member.accountNo!,
      if (member.contactNo != null && member.contactNo!.isNotEmpty) member.contactNo!,
    ].join(' · ');

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.brand.withValues(alpha: 0.1),
                child: Text(
                  member.name.isNotEmpty ? member.name[0].toUpperCase() : '?',
                  style: const TextStyle(color: AppColors.brandDark, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),),
                    ],
                    if (!member.hasCard) ...[
                      const SizedBox(height: 4),
                      const Text('No active card',
                          style: TextStyle(color: AppColors.warning, fontSize: 11, fontWeight: FontWeight.w600),),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (resolving)
                const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${member.points}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),),
                    const Text('pts', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
