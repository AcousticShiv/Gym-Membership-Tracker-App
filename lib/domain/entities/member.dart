enum MemberStatus { active, expiringSoon, expired, onTrial }

class Member {
  final String id;
  final String name;
  final String phone;
  final DateTime joinDate;
  final DateTime? expiryDate;
  final String membershipPlan;
  final bool isOnTrial;
  final DateTime? trialEndDate;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Member({
    required this.id,
    required this.name,
    required this.phone,
    required this.joinDate,
    this.expiryDate,
    required this.membershipPlan,
    this.isOnTrial = false,
    this.trialEndDate,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Member.fromJson(Map<String, dynamic> json) {
    DateTime? nullableDate(String key) {
      final value = json[key] as String?;
      return value == null || value.isEmpty ? null : DateTime.parse(value);
    }

    return Member(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      joinDate: DateTime.parse(json['joinDate'] as String),
      expiryDate: nullableDate('expiryDate'),
      membershipPlan: json['membershipPlan'] as String,
      isOnTrial: json['isOnTrial'] as bool? ?? false,
      trialEndDate: nullableDate('trialEndDate'),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'joinDate': joinDate.toIso8601String(),
      'expiryDate': expiryDate?.toIso8601String(),
      'membershipPlan': membershipPlan,
      'isOnTrial': isOnTrial,
      'trialEndDate': trialEndDate?.toIso8601String(),
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  MemberStatus get status {
    if (isOnTrial) {
      if (trialEndDate != null && trialEndDate!.isBefore(DateTime.now())) {
        return MemberStatus.expired;
      }
      return MemberStatus.onTrial;
    }
    if (expiryDate == null) return MemberStatus.active;
    if (expiryDate!.isBefore(DateTime.now())) return MemberStatus.expired;
    final daysUntilExpiry = expiryDate!.difference(DateTime.now()).inDays;
    if (daysUntilExpiry <= 7) return MemberStatus.expiringSoon;
    return MemberStatus.active;
  }

  int? get daysUntilExpiry {
    if (expiryDate == null) return null;
    return expiryDate!.difference(DateTime.now()).inDays;
  }

  int? get daysUntilTrialEnd {
    if (trialEndDate == null) return null;
    return trialEndDate!.difference(DateTime.now()).inDays;
  }

  Member copyWith({
    String? id,
    String? name,
    String? phone,
    DateTime? joinDate,
    DateTime? expiryDate,
    String? membershipPlan,
    bool? isOnTrial,
    DateTime? trialEndDate,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Member(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      joinDate: joinDate ?? this.joinDate,
      expiryDate: expiryDate ?? this.expiryDate,
      membershipPlan: membershipPlan ?? this.membershipPlan,
      isOnTrial: isOnTrial ?? this.isOnTrial,
      trialEndDate: trialEndDate ?? this.trialEndDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
