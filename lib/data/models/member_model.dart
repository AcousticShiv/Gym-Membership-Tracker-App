import 'package:hive/hive.dart';
import '../../domain/entities/member.dart';

part 'member_model.g.dart';

@HiveType(typeId: 0)
class MemberModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String phone;

  @HiveField(3)
  DateTime joinDate;

  @HiveField(4)
  DateTime? expiryDate;

  @HiveField(5)
  String membershipPlan;

  @HiveField(6)
  bool isOnTrial;

  @HiveField(7)
  DateTime? trialEndDate;

  @HiveField(8)
  String? notes;

  @HiveField(9)
  DateTime createdAt;

  @HiveField(10)
  DateTime updatedAt;

  MemberModel({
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

  factory MemberModel.fromEntity(Member member) {
    return MemberModel(
      id: member.id,
      name: member.name,
      phone: member.phone,
      joinDate: member.joinDate,
      expiryDate: member.expiryDate,
      membershipPlan: member.membershipPlan,
      isOnTrial: member.isOnTrial,
      trialEndDate: member.trialEndDate,
      notes: member.notes,
      createdAt: member.createdAt,
      updatedAt: member.updatedAt,
    );
  }

  Member toEntity() {
    return Member(
      id: id,
      name: name,
      phone: phone,
      joinDate: joinDate,
      expiryDate: expiryDate,
      membershipPlan: membershipPlan,
      isOnTrial: isOnTrial,
      trialEndDate: trialEndDate,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
