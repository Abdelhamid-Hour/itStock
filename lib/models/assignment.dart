// ============================================================================
// TICKET 5 (Membre 5) — Affectations, Restitutions & Règles d'intégrité
// Rôle : Modèle Assignment liant un équipement à un utilisateur (isActive = endDate == null).
// ============================================================================

/// Assignment model linking one equipment to one fictional user over time.
class Assignment {
  final String id;
  final String equipmentId;
  final String userId;
  final DateTime startDate;
  final DateTime? endDate;

  const Assignment({
    required this.id,
    required this.equipmentId,
    required this.userId,
    required this.startDate,
    this.endDate,
  });

  bool get isActive => endDate == null;

  factory Assignment.fromJson(Map<String, dynamic> json) {
    final rawEndDate = json['end_date'] ?? json['endDate'];
    return Assignment(
      id: json['id'] as String,
      equipmentId: (json['equipment_id'] ?? json['equipmentId']) as String,
      userId: (json['user_id'] ?? json['userId']) as String,
      startDate: DateTime.parse(
        (json['start_date'] ?? json['startDate']) as String,
      ),
      endDate: rawEndDate == null ? null : DateTime.parse(rawEndDate as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'equipment_id': equipmentId,
      'user_id': userId,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
    };
  }

  Assignment copyWith({
    String? id,
    String? equipmentId,
    String? userId,
    DateTime? startDate,
    DateTime? endDate,
    bool clearEndDate = false,
  }) {
    return Assignment(
      id: id ?? this.id,
      equipmentId: equipmentId ?? this.equipmentId,
      userId: userId ?? this.userId,
      startDate: startDate ?? this.startDate,
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
    );
  }
}
