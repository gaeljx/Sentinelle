# Décisions

## D1. Mode de la box
**Choix** : box en mode routeur pour l'instant (état réel). Passage en bridge envisagé plus tard.
**Pourquoi** : la box actuelle route et fait le Wi-Fi familial. Je ne veux pas la reconfigurer avant d'avoir validé Sentinelle en maquette.
**Conséquence** : deux niveaux de NAT (box, puis routeur Sentinelle). À documenter dans les limites.
**Date** : 2026-11-07

## D2. Routeur et switch dans la zone Sentinelle
**Choix** : le routeur et le switch font partie de Sentinelle.
**Pourquoi** : je veux les sécuriser moi-même (mots de passe, mises à jour, règles). Une panne du routeur coupe la zone Sentinelle, pas la maison.
**Date** : 2026-11-07

## D3. Règle par défaut : deny by default
**Choix** : tout flux non explicitement autorisé est bloqué et journalisé.
**Pourquoi** : un réseau ouvert par défaut expose tout ce qui n'a pas été pensé. Chaque ouverture doit être justifiée.
**Conséquence** : les invités (salon, VLAN 30) n'ont qu'Internet. Tout autre service s'ouvre au cas par cas.
**Date** : 2026-11-07

## D4. Pi-hole : emplacement
**Choix** : à trancher. Probablement sur le serveur de services, pas sur le routeur.
**Statut** : à trancher.
**Date** : 2026-11-07

## D5. Routeur et serveur de services séparés
**Choix** : le routeur est le pare-feu de la zone, le serveur de services héberge les services (Vaultwarden, SSO, Restic, Syslog, Grafana, Pi-hole).
**Pourquoi** : isoler la panne et la compromission. Une panne du serveur coupe les services, pas la zone.
**Date** : 2026-11-07

## D6. Supervision limitée à deux machines
**Choix** : supervision du PC fixe et du serveur de services uniquement.
**Pourquoi** : je ne supervise que mes appareils. Portable, téléphone et famille restent hors périmètre.
**Date** : 2026-11-07

## D7. Rôle du vieux PC et choix du serveur
**Choix** : le vieux PC (8 Go) est probablement le serveur de services. Un mini PC (2 ports Ethernet, 16 Go) reste une option si le vieux PC est trop juste.
**Statut** : à trancher : à confirmer quand les ports Ethernet et la RAM seront vérifiés.
**Date** : 2026-11-07

## D8. Plan d'adressage : décisions D8.1 à D8.4
Détail et conséquences dans `04-adressage.md`.
- **D8.1** : Samba (10.0.10.20) et Jellyfin (10.0.10.21) restent en VLAN 10 (zone admin).
- **D8.2** : le trunk du point d'accès est étendu au VLAN 99 pour sa gestion (port 4 : VLAN 20, 30 et 99 ; point d'accès en 10.0.99.3).
- **D8.3** : port 7 du switch en VLAN 50 (vestibule : VPN et honeypot, 2 adresses MAC) ; le salon garde les ports 5 et 6.
- **D8.4** : Samba et Jellyfin tournent sur le PC fixe, en adresses fixes (.10, .20, .21), sans réservation DHCP pour le PC fixe ; la VM Kali garde une réservation (.11) ; le port 2 accepte 2 adresses MAC.
**Date** : 2026-11-28

## D9. Règle de bloc
**Choix** : Le bloc par défaut est 10.0.0.0/16. Si l'adresse de la box est dans 10.0.0.0/8, on choisit un autre bloc 10.y.0.0/16 qui ne contient pas l'adresse de la box (par exemple 10.77.0.0/16), on remplace 10.0 partout par 10.y, et on refait les listes de refus. Une seule règle, pas d'exception.
**Date** : 2026-11-28

## D10. VLAN natif des trunks
**Choix** : VLAN natif des trunks = 999 (VLAN dédié, inutilisé), sur Fa0/1 et Fa0/4 du switch et sur la sous-interface Gi0/0.999 du routeur (le mot-clé `native` se met sur une sous-interface, pas sur Gi0/0 : 2911 de Packet Tracer).
**Pourquoi** : éviter le VLAN 1 par défaut.
**Alternative écartée** : VLAN 99 (gestion, déjà étiqueté) ; le natif 99 aurait mis la gestion sans étiquette.
**Date** : 2026-11-28

## D11. Adresse du Node Exporter
**Choix** : 10.0.40.18, dans la chambre forte (VLAN 40), la première adresse libre après Suricata (10.0.40.17).
**Pourquoi** : le serveur de services porte la supervision ; Prometheus (10.0.40.14) l'interroge sur le port 9100, dans le même VLAN, donc sans passage par le routeur.
**Validé par** : l'utilisateur, le 2026-11-29.
**Date** : 2026-11-29
