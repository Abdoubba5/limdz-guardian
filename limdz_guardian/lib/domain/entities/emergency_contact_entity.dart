import 'package:equatable/equatable.dart';

enum ContactRelationship {
  father,
  mother,
  brother,
  sister,
  husband,
  wife,
  son,
  daughter,
  friend,
  colleague,
  doctor,
  other,
}

extension ContactRelationshipExt on ContactRelationship {
  String get labelAr {
    switch (this) {
      case ContactRelationship.father: return 'الأب';
      case ContactRelationship.mother: return 'الأم';
      case ContactRelationship.brother: return 'الأخ';
      case ContactRelationship.sister: return 'الأخت';
      case ContactRelationship.husband: return 'الزوج';
      case ContactRelationship.wife: return 'الزوجة';
      case ContactRelationship.son: return 'الابن';
      case ContactRelationship.daughter: return 'البنت';
      case ContactRelationship.friend: return 'صديق';
      case ContactRelationship.colleague: return 'زميل';
      case ContactRelationship.doctor: return 'الطبيب';
      case ContactRelationship.other: return 'آخر';
    }
  }

  String get icon {
    switch (this) {
      case ContactRelationship.father:
      case ContactRelationship.mother: return '👨‍👩‍👧';
      case ContactRelationship.brother:
      case ContactRelationship.sister: return '👫';
      case ContactRelationship.husband:
      case ContactRelationship.wife: return '💑';
      case ContactRelationship.doctor: return '🩺';
      default: return '👤';
    }
  }
}

class EmergencyContactEntity extends Equatable {
  final String id;
  final String userId;
  final String name;
  final String phone;
  final ContactRelationship relationship;
  final int priority;
  final bool isActive;
  final bool notifyOnSos;
  final bool notifyOnLocation;
  final String? avatarUrl;
  final String? notes;
  final DateTime createdAt;

  const EmergencyContactEntity({
    required this.id,
    required this.userId,
    required this.name,
    required this.phone,
    required this.relationship,
    required this.priority,
    this.isActive = true,
    this.notifyOnSos = true,
    this.notifyOnLocation = false,
    this.avatarUrl,
    this.notes,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, userId, phone];
}
