import '../../../core/models/enums.dart';

class UtilisateurGestion {
  const UtilisateurGestion({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
    required this.actif,
  });

  final int id;
  final String nom;
  final String email;
  final Role role;
  final bool actif;

  factory UtilisateurGestion.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final nom = json['nom'] as String?;
    final email = json['email'] as String?;
    final role = json['role'] as String?;
    if (id is! num ||
        nom == null ||
        email == null ||
        role == null ||
        json['actif'] is! bool) {
      throw const FormatException('Utilisateur de gestion invalide.');
    }
    return UtilisateurGestion(
      id: id.toInt(),
      nom: nom,
      email: email,
      role: Role.fromApi(role),
      actif: json['actif'] as bool,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nom': nom,
        'email': email,
        'role': role.apiValue,
        'actif': actif,
      };
}
