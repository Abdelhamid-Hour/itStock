// ============================================================================
// TICKET 2 (Membre 2) — Inventaire, Recherche, Filtres & Disponibilité déduite
// Rôle : Modèle Equipment + constantes categories/conditions + fromJson/toJson.
// ============================================================================

/// Equipment model representing an IT asset tracked in inventory.
class Equipment {
  static const List<String> categories = [
    'PC Portable',
    'Écran',
    'Serveur',
    'Imprimante',
    'Réseau',
  ];

  static const List<String> conditions = [
    'Bon état',
    'Usagé',
    'En maintenance',
  ];

  final String id;
  final String reference;
  final String name;
  final String category;
  final String condition;

  const Equipment({
    required this.id,
    required this.reference,
    required this.name,
    required this.category,
    required this.condition,
  });

  bool get isInMaintenance => condition == 'En maintenance';

  factory Equipment.fromJson(Map<String, dynamic> json) {
    return Equipment(
      id: json['id'] as String,
      reference: json['reference'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      condition: json['condition'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reference': reference,
      'name': name,
      'category': category,
      'condition': condition,
    };
  }

  Equipment copyWith({
    String? id,
    String? reference,
    String? name,
    String? category,
    String? condition,
  }) {
    return Equipment(
      id: id ?? this.id,
      reference: reference ?? this.reference,
      name: name ?? this.name,
      category: category ?? this.category,
      condition: condition ?? this.condition,
    );
  }
}
