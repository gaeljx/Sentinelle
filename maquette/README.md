# Maquette Packet Tracer

Fichier `maquette-sentinelle.pkt` : topologie de test de Sentinelle.

- Switch 2960 (`SW1`) et routeur 2911 (`deny by default`), configs : `configs/switch-2960-packet-tracer.txt` et `configs/routeur-2911-packet-tracer.txt`.
- Les mots de passe sont des espaces réservés (`CHANGE-ME`).
- Les tests réalisés dans cette maquette et leurs captures sont dans `docs/06-tests.md` et `captures/`.
- Limites : pas de Wi-Fi VLAN, pas de box, pas de serveur côté Internet, pas de services (voir `docs/06-tests.md`, section « 4. Ce qui manque dans la maquette Packet Tracer »), PC en place : VLAN 10 (Fa0/2, PC_ADMIN), VLAN 20 (Fa0/3, PC2), VLAN 30 (Fa0/5, PC_SALON), VLAN 40 (Fa0/8, PC_CHAMBRE_FORTE), VLAN 50 (Fa0/7, PC_VESTIBULE). Pas de machine en VLAN 99, pas de point d'accès sur Fa0/4.
- La maquette `maquette-sentinelle.pkt` est la version du 2026-12-01, après remplacement du switch et réglages SSH. Ses mots de passe sont des valeurs de test, à ne pas réutiliser. Les configs de référence sont `configs/switch-2960-packet-tracer.txt` et `configs/routeur-2911-packet-tracer.txt`.
