# Maquette Packet Tracer

Fichier `maquette-sentinelle.pkt` : topologie de test de Sentinelle.

- Switch 2960 (`SW1`) et routeur 2911 (`R1`), configs : `configs/switch-2960-packet-tracer.txt` et `configs/routeur-2911-packet-tracer.txt`.
- Les mots de passe sont des espaces réservés (`CHANGE-ME`).
- Les tests réalisés dans cette maquette et leurs captures sont dans `docs/06-tests.md` et `captures/`.
- Limites : pas de Wi-Fi VLAN, pas de box, pas de serveur côté Internet, pas de services (voir `docs/06-tests.md`, section « 4. Ce qui manque dans la maquette Packet Tracer »), pas de PC en VLAN 50 (à ajouter sur Fa0/7) ; VLAN 40 : machine prévue sur Fa0/8, pas encore branchée.
- La maquette `maquette-sentinelle.pkt` a été enregistrée avant le passage au VLAN natif 999 : elle contient le natif 1. À recoller avec `configs/switch-2960-packet-tracer.txt` et `configs/routeur-2911-packet-tracer.txt`, puis à enregistrer à nouveau.
