import '../../../core/models/enums.dart';

/// Profil utilisateur renvoyé par le backend.
class Utilisateur {
  const Utilisateur({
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

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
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
      throw const FormatException('Profil utilisateur incomplet.');
    }

    return Utilisateur(
      id: idBrut.toInt(),
      nom: nom.trim(),
      email: email.trim(),
      role: Role.fromApi(roleBrut),
      actif: json['actif'] as bool? ?? true,
    );
  }

  factory Utilisateur.fromJwtClaims(Map<String, dynamic> claims) {
    final idBrut = claims['uid'];
    final id = idBrut is num
        ? idBrut.toInt()
        : int.tryParse('${idBrut ?? ''}') ?? 0;
    final nom = claims['nom'] as String?;
    final email = claims['sub'] as String?;
    final roleBrut = claims['role'] as String?;

    if (id <= 0 ||
        nom == null ||
        nom.trim().isEmpty ||
        email == null ||
        email.trim().isEmpty ||
        roleBrut == null) {
      throw const FormatException('Jeton JWT incomplet.');
    }

    return Utilisateur(
      id: id,
      nom: nom.trim(),
      email: email.trim(),
      role: Role.fromApi(roleBrut),
      actif: true,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'nom': nom,
      'email': email,
      'role': role.apiValue,
      'actif': actif,
    };
  }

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

  bool get isUser => role.isUser;

  bool get isAgent => role.isAgent;

  bool get isAdjoint => role.isAdjoint;

  bool get isAdmin => role.isAdmin;

  bool get isStaff => role.isStaff;

  static String _initiale(String valeur) {
    if (valeur.isEmpty) {
      return '';
    }
    return valeur.substring(0, 1).toUpperCase();
  }
}
