// ============================================================================
// TICKET 1 (Membre 1) — App Shell, Configuration, Utilisateurs & Tableau de bord
// Rôle : Modèle User représentant les utilisateurs fictifs emprunteurs.
// ============================================================================

/// Fictional staff user who can borrow IT equipment.
class User {
  final String id;
  final String name;

  const User({
    required this.id,
    required this.name,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}
