import 'package:hive/hive.dart';
import '../../core/constants.dart';
import '../../domain/entities/member.dart';
import '../models/member_model.dart';

class MemberRepository {
  late Box<MemberModel> _memberBox;

  Future<void> init() async {
    _memberBox = await Hive.openBox<MemberModel>(AppConstants.memberBoxName);
  }

  List<Member> getAllMembers() {
    return _memberBox.values.map((model) => model.toEntity()).toList();
  }

  Member? getMember(String id) {
    final model = _memberBox.get(id);
    return model?.toEntity();
  }

  Future<void> addMember(Member member) async {
    final model = MemberModel.fromEntity(member);
    await _memberBox.put(member.id, model);
  }

  Future<void> updateMember(Member member) async {
    final model = MemberModel.fromEntity(member);
    await _memberBox.put(member.id, model);
  }

  Future<void> deleteMember(String id) async {
    await _memberBox.delete(id);
  }

  Future<void> replaceAllMembers(List<Member> members) async {
    await _memberBox.clear();
    await _memberBox.putAll({
      for (final member in members) member.id: MemberModel.fromEntity(member),
    });
  }

  Future<void> clearAllMembers() async {
    await _memberBox.clear();
  }

  List<Member> getMembersByStatus(MemberStatus status) {
    return getAllMembers().where((m) => m.status == status).toList();
  }

  List<Member> searchMembers(String query) {
    final lowerQuery = query.toLowerCase();
    return getAllMembers().where((m) {
      return m.name.toLowerCase().contains(lowerQuery) ||
          m.phone.contains(query);
    }).toList();
  }

  // Stats
  int get totalMembers => getAllMembers().length;
  int get activeMembers =>
      getAllMembers().where((m) => m.status == MemberStatus.active).length;
  int get expiringSoonMembers => getAllMembers()
      .where((m) => m.status == MemberStatus.expiringSoon)
      .length;
  int get expiredMembers =>
      getAllMembers().where((m) => m.status == MemberStatus.expired).length;
  int get onTrialMembers =>
      getAllMembers().where((m) => m.status == MemberStatus.onTrial).length;
}
