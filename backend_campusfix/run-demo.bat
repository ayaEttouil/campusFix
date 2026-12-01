@echo off
title CampusFix - backend de demonstration (H2)
cd /d C:\Users\ayaet\campusFix\backend_campusfix

echo Demarrage du backend CampusFix en profil test (H2, donnees initiales + demo)...
echo Swagger : http://localhost:8080/swagger-ui.html
echo Comptes  : admin@campusfix.ma / adjoint@campusfix.ma / agent@campusfix.ma / user@campusfix.ma
echo Comptes demo supplementaires : adjoint2@ / agent.reseau@ / agent.materiel@ / agent.salle@ / etudiant2@ a etudiant4@
echo Mot de passe de demonstration : CampusFix2026!
echo 40 tickets, commentaires, historiques et 6 rapports seront crees.
echo.

call mvnw.cmd spring-boot:run -Dspring-boot.run.profiles=test -Dspring-boot.run.useTestClasspath=true "-Dspring-boot.run.arguments=--app.initial-data.enabled=true --app.initial-data.seed-sample-data=true --app.initial-data.mot-de-passe-demo=CampusFix2026! --server.port=8080"

echo.
echo Le backend est arrete.
pause
