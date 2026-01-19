1 – verifié mon emplacement avec pwd
2 – Je me suis positionné dans le repertoire « Documents » avec cd
3 – J’ai créer le fichier « health_indicator.sh » qui sera mon fichier de script bash
4 – Je l’ai rendu excecutable avec « chmod +x »
5 – Edité le fichier avec « nano »
6 – J’ai ajouté la ligne « Shebang » pour specifier l’interpreteur
7- J’ai implémenté les 5 fonctionnalités
8 – J’ai créé le fichier « system_health.log » dans le repertoire « /var/log/ »
         sudo touch /var/log/system_health.log
9 – J’ai donné les droits necessaires : 
         sudo chmod 666 /var/log/system_health.log
10 - J'ai redirigé toutes les sorties en une seul fois avec 
     {
       ....
     } >> "${LOG_FILE}"
11 - J'ai ajouter le timestamp au titre
