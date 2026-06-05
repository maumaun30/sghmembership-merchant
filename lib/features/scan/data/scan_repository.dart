import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/dio_client.dart';
import 'scan_models.dart';

/// The scan → transaction loop. Mirrors Staff/ScanController + Staff/TransactionController.
class ScanRepository {
  ScanRepository(this._client);
  final DioClient _client;

  /// POST /api/v1/scan/lookup — decode + validate a member/claim QR token.
  Future<ScanResult> lookup(String qrPayload) async {
    final res = await _client.raw.post('/scan/lookup', data: {'qr_payload': qrPayload});
    final data = (res.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return ScanResult.fromJson(data);
  }

  /// GET /api/v1/scan/members?search= — manual lookup when a QR won't scan.
  Future<List<MemberSearchResult>> searchMembers(String query) async {
    final res = await _client.raw.get('/scan/members', queryParameters: {'search': query});
    final list = (res.data as Map<String, dynamic>)['data'] as List? ?? const [];
    return list
        .map((e) => MemberSearchResult.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /api/v1/scan/members/{id} — full transaction context for a chosen member.
  Future<ScanResult> memberContext(int memberId) async {
    final res = await _client.raw.get('/scan/members/$memberId');
    final data = (res.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return ScanResult.fromJson(data);
  }

  /// POST /api/v1/transactions — record the spend and award points.
  /// [idempotencyKey] (a client UUID) makes retries safe.
  Future<TxnReceipt> recordTransaction({
    required int memberId,
    required int memberLopId,
    required double amount,
    String? receiptNo,
    required String idempotencyKey,
  }) async {
    final res = await _client.raw.post(
      '/transactions',
      data: {
        'member_id': memberId,
        'member_lop_id': memberLopId,
        'amount': amount,
        if (receiptNo != null && receiptNo.isNotEmpty) 'receipt_no': receiptNo,
      },
      options: Options(headers: {'Idempotency-Key': idempotencyKey}),
    );
    final body = res.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    return TxnReceipt.fromJson(data, idempotent: body['idempotent'] == true);
  }

  /// GET /api/v1/staff/today — this staff member's running totals.
  Future<TodayStats> today() async {
    final res = await _client.raw.get('/staff/today');
    final data = (res.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return TodayStats.fromJson(data);
  }
}

final scanRepositoryProvider =
    Provider<ScanRepository>((ref) => ScanRepository(ref.watch(dioClientProvider)));

/// Today's KPI strip, auto-refreshed after each recorded transaction.
final todayStatsProvider = FutureProvider.autoDispose<TodayStats>((ref) {
  return ref.watch(scanRepositoryProvider).today();
});
