/// Result of POST /api/v1/scan/lookup.
class ScanResult {
  ScanResult({
    required this.type,
    required this.member,
    required this.privileges,
    this.claimPrivilege,
  });

  /// 'member' (membership QR — pick a privilege) or 'claim' (specific privilege token).
  final String type;
  final ScannedMember member;
  final List<ScanPrivilege> privileges;

  /// Present only for a claim token.
  final ScanPrivilege? claimPrivilege;

  bool get isClaim => type == 'claim';

  factory ScanResult.fromJson(Map<String, dynamic> j) {
    final m = j['member'] as Map<String, dynamic>;
    final privs = (j['privileges'] as List?)
            ?.map((e) => ScanPrivilege.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [];
    final claim = j['privilege'] is Map<String, dynamic>
        ? ScanPrivilege.fromJson(j['privilege'] as Map<String, dynamic>)
        : null;
    return ScanResult(
      type: (j['type'] ?? 'member') as String,
      member: ScannedMember.fromJson(m),
      privileges: privs,
      claimPrivilege: claim,
    );
  }
}

class ScannedMember {
  ScannedMember({
    required this.id,
    required this.name,
    this.accountNo,
    this.tier,
    required this.points,
    this.memberPromoId,
    this.everySpent = 100,
  });

  final int id;
  final String name;
  final String? accountNo;
  final String? tier;
  final int points;
  final int? memberPromoId;

  /// Peso spend that earns 1 point (for the live keypad preview).
  final int everySpent;

  factory ScannedMember.fromJson(Map<String, dynamic> j) => ScannedMember(
        id: (j['id'] as num).toInt(),
        name: (j['name'] ?? 'Member') as String,
        accountNo: j['account_no'] as String?,
        tier: j['tier'] as String?,
        points: (j['points'] as num?)?.toInt() ?? 0,
        memberPromoId: (j['member_promo_id'] as num?)?.toInt(),
        everySpent: (j['every_spent'] as num?)?.toInt() ?? 100,
      );
}

class ScanPrivilege {
  ScanPrivilege({required this.id, required this.name});

  final int id;
  final String name;

  factory ScanPrivilege.fromJson(Map<String, dynamic> j) => ScanPrivilege(
        id: (j['id'] as num).toInt(),
        name: (j['name'] ?? 'Privilege') as String,
      );
}

/// Result of POST /api/v1/transactions (the receipt).
class TxnReceipt {
  TxnReceipt({
    required this.id,
    required this.totalAmount,
    required this.pointsEarned,
    required this.everySpent,
    this.receiptNo,
    this.dateClaimed,
    this.memberName,
    this.accountNo,
    this.privilege,
    this.store,
    this.staffName,
    this.idempotent = false,
  });

  final int id;
  final double totalAmount;
  final int pointsEarned;
  final int everySpent;
  final String? receiptNo;
  final String? dateClaimed;
  final String? memberName;
  final String? accountNo;
  final String? privilege;
  final String? store;
  final String? staffName;
  final bool idempotent;

  factory TxnReceipt.fromJson(Map<String, dynamic> j, {bool idempotent = false}) => TxnReceipt(
        id: (j['id'] as num).toInt(),
        totalAmount: (j['total_amount'] as num?)?.toDouble() ?? 0,
        pointsEarned: (j['points_earned'] as num?)?.toInt() ?? 0,
        everySpent: (j['every_spent'] as num?)?.toInt() ?? 0,
        receiptNo: j['receipt_no'] as String?,
        dateClaimed: j['date_claimed'] as String?,
        memberName: j['member_name'] as String?,
        accountNo: j['account_no'] as String?,
        privilege: j['privilege'] as String?,
        store: j['store'] as String?,
        staffName: j['staff_name'] as String?,
        idempotent: idempotent,
      );
}

/// A row from GET /api/v1/scan/members?search= (manual lookup list).
class MemberSearchResult {
  MemberSearchResult({
    required this.id,
    required this.name,
    this.accountNo,
    this.contactNo,
    this.tier,
    required this.points,
    required this.hasCard,
  });

  final int id;
  final String name;
  final String? accountNo;
  final String? contactNo;
  final String? tier;
  final int points;
  final bool hasCard;

  factory MemberSearchResult.fromJson(Map<String, dynamic> j) => MemberSearchResult(
        id: (j['id'] as num).toInt(),
        name: (j['name'] ?? 'Member') as String,
        accountNo: j['account_no'] as String?,
        contactNo: j['contact_no'] as String?,
        tier: j['tier'] as String?,
        points: (j['points'] as num?)?.toInt() ?? 0,
        hasCard: j['has_card'] == true,
      );
}

/// Result of GET /api/v1/staff/today.
class TodayStats {
  TodayStats({required this.transactions, required this.grossAmount, required this.pointsIssued});

  final int transactions;
  final double grossAmount;
  final int pointsIssued;

  factory TodayStats.fromJson(Map<String, dynamic> j) => TodayStats(
        transactions: (j['transactions'] as num?)?.toInt() ?? 0,
        grossAmount: (j['gross_amount'] as num?)?.toDouble() ?? 0,
        pointsIssued: (j['points_issued'] as num?)?.toInt() ?? 0,
      );
}
