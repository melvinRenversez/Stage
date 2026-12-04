#!/bin/sh

IP="10.200.1.2"
MAX=200
COUNT=1

while [ "$COUNT" -le "$MAX" ]; do
    echo "[PING] Tentative $COUNT/$MAX vers $IP..."

    if ping -c 1 -W 1 "$IP" >/dev/null 2>&1; then
        echo "[OK] Connexion reussie vers $IP !"
        exit 0
    fi

    COUNT=$((COUNT + 1))
    sleep 2
done

echo "[ERREUR] Echec après $MAX tentatives."
exit 1