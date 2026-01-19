#!/bin/bash

# Je sauvegarde le chemin de destination dans une variable
LOG_FILE="/var/log/system_health.log"
DATE=$(date) 
TIMESTAMP=$(date +%s)

{
# Je vais utiliser echo sans contenu pour faire un saut de ligne
echo ""
echo "===== RAPPORT SUR LA SANTÉ DU SYSTÈME N° : ${TIMESTAMP} ===="
echo "DATE :  $DATE"
echo "=========================================="

echo ""
# Information système 
echo "==== SYSTEM INFORMATION SYSTEME ========="
echo "Hostname      : $(hostname)"
echo "Kernel Version: $(uname -r)"
echo "OS Version    : $(lsb_release -a)"
echo "Uptime        : $(uptime -p)"

echo ""
# CPU ET MEMOIRE
echo "==== Les 5 processus les plus gourmands en CPU ==="
ps -eo pid,comm,%cpu --sort=-%cpu | head -n 5
echo ""

CPU=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}')
echo "Utilisation Globale du processeur : ${CPU}%"
echo ""

echo "===== UTILISATION DE LA MEMOIRE ====="
free -h
echo ""

# Récupération des valeurs depuis free -h
USED=$(free -h | awk '/Mem:/ {print $3}')
FREE=$(free -h | awk '/Mem:/ {print $4}')
TOTAL=$(free -h | awk '/Mem:/ {print $2}')

echo "Résumé mémoire: Utilisé ${USED} / Libre ${FREE} / Total ${TOTAL}"


# Utilisation du disque
echo ""
echo "===== UTILISATION DES DISQUES ====="
df -h | grep '^/' | while read line; do
  USED=$(echo $line | awk '{print $3}')
  TOTAL=$(echo $line | awk '{print $2}')
  PERCENT=$(echo $line | awk '{print $5}')
  MOUNT=$(echo $line | awk '{print $6}')
  echo "Disque ${MOUNT} : Utilisé ${USED} /  Total ${TOTAL} soit: ${PERCENT} utilisé"
done

echo ""
echo "===== VERIFICATION DES SEUILS ====="
#Initialisation du compteur d'alertes
nbreAlertes=0

while read line; do
  USE=$(echo "$line" | awk '{print $5}' | sed 's/%//')
  PART=$(echo "$line" | awk '{print $1}')
  MOUNT=$(echo "$line" | awk '{print $6}')

  if [ "$USE" -gt 80 ]; then
    echo "ALERTE: La partition $PART montée sur $MOUNT est utilisée à ${USE}%"
  fi

done < <(df -h | grep '^/')

if [ "$nbreAlertes" -eq 0 ]; then
  echo "Aucune partition n'est utilisée à plus de 80%"
fi


echo ""
echo "===== INFORMATIONS RESEAU ====="
# Affichage de l'adresse IP principale
IP=$(ip a | grep "inet " | grep -v "127.0.0.1" | awk '{print $2}' | cut -d/ -f1)

if [ -z "$IP" ]; then
  echo "Adresse IP: non détectée"
else
  echo "Adresse IP: $IP"
fi

echo ""
echo "===== TEST DE CONNECTIVITE ====="

ping -c 2 google.com > /dev/null 2>&1

if [ $? -eq 0 ]; then
  echo "Connexion Internet: OK (google.com joignable)"
else
  echo "Connexion Internet: ECHEC"
fi


echo ""
echo "===== ETAT DES SERVICES ====="
# Liste des services à surveiller
SERVICES=("ssh" "apache2" "mysql" "cron" "nginx" "docker" "postgresql" "mariadb" "redis")

for service in "${SERVICES[@]}"; do

  systemctl is-active --quiet $service

  if [ $? -eq 0 ]; then
    echo "Service $service : ACTIF"
  else
    echo "Service $service : INACTIF ou NON INSTALLE"
  fi

done

echo ""
echo "===== FIN DU RAPPORT ====="
echo ""

} >> "${LOG_FILE}"