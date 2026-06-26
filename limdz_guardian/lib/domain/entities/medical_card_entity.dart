import 'package:equatable/equatable.dart';

enum BloodType { aPos, aNeg, bPos, bNeg, abPos, abNeg, oPos, oNeg, unknown }

extension BloodTypeExt on BloodType {
  String get label {
    switch (this) {
      case BloodType.aPos: return 'A+';
      case BloodType.aNeg: return 'A-';
      case BloodType.bPos: return 'B+';
      case BloodType.bNeg: return 'B-';
      case BloodType.abPos: return 'AB+';
      case BloodType.abNeg: return 'AB-';
      case BloodType.oPos: return 'O+';
      case BloodType.oNeg: return 'O-';
      case BloodType.unknown: return 'غير معروف';
    }
  }
}

class MedicalCardEntity extends Equatable {
  final String id;
  final String userId;
  final BloodType bloodType;
  final List<String> allergies;
  final List<String> chronicDiseases;
  final List<String> medications;
  final String? doctorName;
  final String? doctorPhone;
  final String? insuranceProvider;
  final String? insuranceNumber;
  final String? emergencyNotes;
  final String? qrCodeData;
  final bool isPublic; // accessible via QR without auth
  final DateTime updatedAt;

  const MedicalCardEntity({
    required this.id,
    required this.userId,
    required this.bloodType,
    this.allergies = const [],
    this.chronicDiseases = const [],
    this.medications = const [],
    this.doctorName,
    this.doctorPhone,
    this.insuranceProvider,
    this.insuranceNumber,
    this.emergencyNotes,
    this.qrCodeData,
    this.isPublic = true,
    required this.updatedAt,
  });

  bool get hasAllergies => allergies.isNotEmpty;
  bool get hasMedications => medications.isNotEmpty;
  bool get hasChronicDiseases => chronicDiseases.isNotEmpty;
  bool get hasDoctor => doctorName != null && doctorName!.isNotEmpty;

  @override
  List<Object?> get props => [id, userId, bloodType, updatedAt];
}
