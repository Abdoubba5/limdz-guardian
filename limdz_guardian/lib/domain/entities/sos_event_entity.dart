import 'package:equatable/equatable.dart';

enum SosLevel { low, medium, high, critical }
enum SosStatus { active, acknowledged, resolved, cancelled }
enum SosTriggerType { button, silent, voice, autoDetected, timer }

class SosEventEntity extends Equatable {
  final String id;
  final String userId;
  final SosLevel level;
  final SosStatus status;
  final SosTriggerType triggerType;
  final double latitude;
  final double longitude;
  final String? address;
  final String? photoUrl;
  final String? audioUrl;
  final String deviceInfo;
  final List<String> notifiedContacts;
  final bool smsSent;
  final bool isOffline;
  final DateTime triggeredAt;
  final DateTime? resolvedAt;
  final String? notes;

  const SosEventEntity({
    required this.id,
    required this.userId,
    required this.level,
    required this.status,
    required this.triggerType,
    required this.latitude,
    required this.longitude,
    this.address,
    this.photoUrl,
    this.audioUrl,
    required this.deviceInfo,
    required this.notifiedContacts,
    this.smsSent = false,
    this.isOffline = false,
    required this.triggeredAt,
    this.resolvedAt,
    this.notes,
  });

  bool get isActive => status == SosStatus.active;
  bool get isResolved => status == SosStatus.resolved;

  @override
  List<Object?> get props => [id, userId, status, triggeredAt];
}
