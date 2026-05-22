import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants.dart';
import '../../data/repositories/member_repository.dart';
import '../../domain/entities/member.dart';

class MemberProvider extends ChangeNotifier {
  final MemberRepository _repository;
  final Uuid _uuid = const Uuid();

  List<Member> _members = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';

  MemberProvider(this._repository);

  List<Member> get allMembers => List.unmodifiable(_members);

  List<Member> get members => _searchQuery.isEmpty
      ? _members
      : _members.where((m) {
          final query = _searchQuery.toLowerCase();
          return m.name.toLowerCase().contains(query) ||
              m.phone.contains(_searchQuery);
        }).toList();

  List<Member> get activeMembers =>
      _members.where((m) => m.status == MemberStatus.active).toList();

  List<Member> get expiringSoonMembers =>
      _members.where((m) => m.status == MemberStatus.expiringSoon).toList();

  List<Member> get expiredMembers =>
      _members.where((m) => m.status == MemberStatus.expired).toList();

  List<Member> get onTrialMembers =>
      _members.where((m) => m.status == MemberStatus.onTrial).toList();

  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;

  // Stats
  int get totalMembers => _members.length;
  int get activeCount => activeMembers.length;
  int get expiringSoonCount => expiringSoonMembers.length;
  int get expiredCount => expiredMembers.length;
  int get onTrialCount => onTrialMembers.length;

  Future<void> loadMembers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _members = _repository.getAllMembers();
      _members.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } catch (e) {
      _error = 'Failed to load members: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> addMember({
    required String name,
    required String phone,
    required DateTime joinDate,
    required String membershipPlan,
    bool isOnTrial = false,
    DateTime? trialEndDate,
    int? customDays,
    String? notes,
  }) async {
    DateTime? expiryDate;

    if (isOnTrial) {
      trialEndDate ??= joinDate.add(const Duration(days: 7));
    } else {
      final days =
          customDays ?? AppConstants.planDurations[membershipPlan] ?? 30;
      expiryDate = joinDate.add(Duration(days: days));
    }

    final member = Member(
      id: _uuid.v4(),
      name: name,
      phone: phone,
      joinDate: joinDate,
      expiryDate: expiryDate,
      membershipPlan: isOnTrial ? 'Trial' : membershipPlan,
      isOnTrial: isOnTrial,
      trialEndDate: trialEndDate,
      notes: notes,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _repository.addMember(member);
    await loadMembers();
  }

  Future<void> updateMember(Member member) async {
    await _repository.updateMember(member);
    await loadMembers();
  }

  Future<void> deleteMember(String id) async {
    await _repository.deleteMember(id);
    await loadMembers();
  }

  Future<void> replaceAllMembers(List<Member> members) async {
    await _repository.replaceAllMembers(members);
    await loadMembers();
  }

  Future<void> clearAllMembers() async {
    await _repository.clearAllMembers();
    await loadMembers();
  }

  Future<void> convertTrialToPaid(
    String memberId,
    String membershipPlan,
    DateTime joinDate,
    int? customDays,
  ) async {
    final member = _members.firstWhere((m) => m.id == memberId);
    final days = customDays ?? AppConstants.planDurations[membershipPlan] ?? 30;
    final expiryDate = joinDate.add(Duration(days: days));

    final updatedMember = member.copyWith(
      isOnTrial: false,
      trialEndDate: null,
      membershipPlan: membershipPlan,
      expiryDate: expiryDate,
      joinDate: joinDate,
    );

    await _repository.updateMember(updatedMember);
    await loadMembers();
  }

  Future<void> renewMembership(
    String memberId,
    String membershipPlan,
    int? customDays,
  ) async {
    final member = _members.firstWhere((m) => m.id == memberId);
    final days = customDays ?? AppConstants.planDurations[membershipPlan] ?? 30;
    final newExpiryDate = DateTime.now().add(Duration(days: days));

    final updatedMember = member.copyWith(
      membershipPlan: membershipPlan,
      expiryDate: newExpiryDate,
      joinDate: DateTime.now(),
    );

    await _repository.updateMember(updatedMember);
    await loadMembers();
  }

  Member? getMemberById(String id) {
    try {
      return _members.firstWhere((m) => m.id == id);
    } catch (e) {
      return null;
    }
  }
}
