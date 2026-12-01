class Categorie {
  const Categorie({required this.id, required this.nom});

  final int id;
  final String nom;

  factory Categorie.fromJson(Map<String, dynamic> json) {
    final idBrut = json['id'];
    final nom = json['nom'] as String?;

    if (idBrut is! num || nom == null || nom.trim().isEmpty) {
      throw const FormatException('Catégorie invalide.');
    }

    return Categorie(id: idBrut.toInt(), nom: nom.trim());
  }

  Map<String, dynamic> toJson() => <String, dynamic>{'id': id, 'nom': nom};

  @override
  bool operator ==(Object other) {
    return other is Categorie && other.id == id && other.nom == nom;
  }

  @override
  int get hashCode => Object.hash(id, nom);
}
