import 'package:campusfix_mobile/core/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Role', () {
    test('convertit les rôles de l’API', () {
      expect(Role.fromApi('USER'), Role.user);
      expect(Role.fromApi('agent'), Role.agent);
      expect(Role.fromApi('ADJOINT'), Role.adjoint);
      expect(Role.fromApi('ADMIN'), Role.admin);
    });

    test('expose les helpers de rôle', () {
      expect(Role.admin.isAdmin, isTrue);
      expect(Role.admin.isStaff, isTrue);
      expect(Role.adjoint.isAdjoint, isTrue);
      expect(Role.agent.isAgent, isTrue);
      expect(Role.user.isUser, isTrue);
      expect(Role.user.isStaff, isFalse);
    });

    test('rejette un rôle inconnu', () {
      expect(() => Role.fromApi('SUPER_ADMIN'), throwsFormatException);
    });
  });

  group('StatutTicket', () {
    test('convertit les statuts et expose les libellés', () {
      expect(StatutTicket.fromApi('NOUVELLE'), StatutTicket.nouvelle);
      expect(StatutTicket.fromApi('EN_COURS').label, 'En cours');
      expect(StatutTicket.fromApi('EN_ATTENTE').label, 'En attente');
      expect(StatutTicket.fromApi('CLOTUREE').estCloture, isTrue);
      expect(StatutTicket.fromApi('NOUVELLE').estActive, isTrue);
    });

    test('rejette un statut inconnu', () {
      expect(
        () => StatutTicket.fromApi('ANNULEE'),
        throwsFormatException,
      );
    });
  });

  group('Priorite', () {
    test('convertit les priorités et expose les libellés', () {
      expect(Priorite.fromApi('HAUTE'), Priorite.haute);
      expect(Priorite.fromApi('MOYENNE').label, 'Moyenne');
      expect(Priorite.fromApi('BASSE').label, 'Basse');
    });

    test('rejette une priorité inconnue', () {
      expect(() => Priorite.fromApi('URGENTE'), throwsFormatException);
    });
  });
}
