enum StatutRapport {
  brouillon('BROUILLON', 'Brouillon'),
  envoye('ENVOYE', 'Envoyé'),
  lu('LU', 'Lu');

  const StatutRapport(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static StatutRapport fromApi(String? value) {
    final statut = value?.trim().toUpperCase();
    for (final element in values) {
      if (element.apiValue == statut) {
        return element;
      }
    }
    throw FormatException('Statut de rapport inconnu : $value');
  }
}
