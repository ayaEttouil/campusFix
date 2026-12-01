import 'package:campusfix_mobile/core/models/enums.dart';
import 'package:campusfix_mobile/features/auth/data/auth_session.dart';
import 'package:campusfix_mobile/features/auth/data/utilisateur.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Utilisateur', () {
    test('parse le profil renvoyé par le login', () {
      final utilisateur = Utilisateur.fromJson(<String, dynamic>{
        'id': 1,
        'nom': 'Administrateur CampusFix',
        'email': 'admin@campusfix.ma',
        'role': 'ADMIN',
        'actif': true,
      });

      expect(utilisateur.id, 1);
      expect(utilisateur.nom, 'Administrateur CampusFix');
      expect(utilisateur.email, 'admin@campusfix.ma');
      expect(utilisateur.role, Role.admin);
      expect(utilisateur.actif, isTrue);
      expect(utilisateur.isAdmin, isTrue);
      expect(utilisateur.isStaff, isTrue);
      expect(utilisateur.initiales, 'AC');
    });

    test('parse les claims du JWT', () {
      final utilisateur = Utilisateur.fromJwtClaims(<String, dynamic>{
        'uid': 2,
        'nom': 'Adjoint Test',
        'sub': 'adjoint@campusfix.ma',
        'role': 'ADJOINT',
      });

      expect(utilisateur.id, 2);
      expect(utilisateur.nom, 'Adjoint Test');
      expect(utilisateur.email, 'adjoint@campusfix.ma');
      expect(utilisateur.role, Role.adjoint);
      expect(utilisateur.actif, isTrue);
      expect(utilisateur.isAdjoint, isTrue);
      expect(utilisateur.initiales, 'AT');
    });

    test('calcule les initiales d’un nom simple', () {
      const utilisateur = Utilisateur(
        id: 3,
        nom: 'Agent',
        email: 'agent@campusfix.ma',
        role: Role.agent,
        actif: true,
      );

      expect(utilisateur.initiales, 'A');
    });

    test('rejette un profil incomplet', () {
      expect(
        () => Utilisateur.fromJson(<String, dynamic>{'id': 1}),
        throwsFormatException,
      );
    });

    test('rejette un JWT incomplet', () {
      expect(
        () => Utilisateur.fromJwtClaims(<String, dynamic>{
          'uid': 0,
          'nom': 'Test',
          'role': 'USER',
        }),
        throwsFormatException,
      );
    });
  });

  group('AuthSession', () {
    test('parse la réponse de connexion', () {
      final session = AuthSession.fromLoginJson(<String, dynamic>{
        'token': 'jeton-test',
        'type': 'Bearer',
        'expiresIn': 86400,
        'role': 'USER',
        'utilisateur': <String, dynamic>{
          'id': 4,
          'nom': 'Étudiant Test',
          'email': 'user@campusfix.ma',
          'role': 'USER',
          'actif': true,
        },
      });

      expect(session.token, 'jeton-test');
      expect(session.utilisateur.email, 'user@campusfix.ma');
      expect(session.utilisateur.role, Role.user);
    });

    test('rejette une réponse sans jeton', () {
      expect(
        () => AuthSession.fromLoginJson(<String, dynamic>{
          'utilisateur': <String, dynamic>{},
        }),
        throwsFormatException,
      );
    });
  });
}
