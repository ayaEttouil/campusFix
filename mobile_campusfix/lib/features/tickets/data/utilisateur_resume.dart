import '../../../core/models/enums.dart';

class UtilisateurResume {
  const UtilisateurResume({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
  });

  final int id;
  final String nom;
  final String email;
  final Role role;

  factory UtilisateurResume.fromJson(Map<String, dynamic> json) {
    final idBrut = json['id'];
    final nom = json['nom'] as String?;
    final email = json['email'] as String?;
    final roleBrut = json['role'] as String?;

    if (idBrut is! num ||
        nom == null ||
        nom.trim().isEmpty ||
        email == null ||
        email.trim().isEmpty ||
        roleBrut == null) {
      throw const FormatException('Utilisateur résumé invalide.');
    }

    return UtilisateurResume(
      id: idBrut.toInt(),
      nom: nom.trim(),
      email: email.trim(),
      role: Role.fromApi(roleBrut),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'nom': nom,
        'email': email,
        'role': role.apiValue,
      };

  String get initiales {
    final morceaux = nom
        .trim()
        .split(RegExp(r'\s+'))
        .where((morceau) => morceau.isNotEmpty)
        .toList();

    if (morceaux.isEmpty) {
      return '?';
    }
    if (morceaux.length == 1) {
      return _initiale(morceaux.first);
    }
    return '${_initiale(morceaux.first)}${_initiale(morceaux.last)}';
  }

  static String _initiale(String valeur) {
    if (valeur.isEmpty) {
      return '';
    }
    return valeur.substring(0, 1).toUpperCase();
  }
}
