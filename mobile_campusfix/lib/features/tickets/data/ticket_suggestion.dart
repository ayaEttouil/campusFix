import '../../../core/models/enums.dart';

class TicketSuggestion {
  const TicketSuggestion({
    required this.categorieId,
    required this.categorie,
    required this.priorite,
  });

  final int categorieId;
  final String categorie;
  final Priorite priorite;

  factory TicketSuggestion.fromJson(Map<String, dynamic> json) {
    final categorieIdBrut = json['categorieId'];
    final categorie = json['categorie'] as String?;
    final prioriteBrute = json['priorite'] as String?;

    if (categorieIdBrut is! num ||
        categorie == null ||
        categorie.trim().isEmpty ||
        prioriteBrute == null) {
      throw const FormatException('Suggestion invalide.');
    }

    return TicketSuggestion(
      categorieId: categorieIdBrut.toInt(),
      categorie: categorie.trim(),
      priorite: Priorite.fromApi(prioriteBrute),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'categorieId': categorieId,
        'categorie': categorie,
        'priorite': priorite.apiValue,
      };
}
