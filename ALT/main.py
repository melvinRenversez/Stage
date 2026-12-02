import time
import json

data = {}

for i in range(1, 65536):
    try:
        resultat = chr(i)

        data[str(i)] = resultat

        print(f"ALT+{i} = {repr(resultat)}")

    except ValueError:
        data[str(i)] = None

    # Sauvegarde progressive
    with open("data.json", "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=4)

    time.sleep(0.01)

print("Terminé ! Résultats enregistrés dans data.json")