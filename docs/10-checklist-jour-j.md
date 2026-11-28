# 10 - Checklist du jour du branchement

Statut : **non appliquée**. À suivre dans l'ordre, case par case. Les valeurs de [Adressage](04-adressage.md) sont figées pour la maquette ; ce jour sert à les confronter au réseau réel.

Liens : [Adressage](04-adressage.md) · [Règles](05-regles.md) · [Tests](06-tests.md) · [Limites](07-limites.md) · [Exemples de configuration](../configs/README.md)

> Aucune attaque ni test d'intrusion sur la box ou le réseau familial. Les tests offensifs restent dans un lab isolé. Sur le réseau réel : vérifications de ses propres équipements.

## 0. Prérequis (avant tout branchement)

- [ ] Redirection de la box : port 51820/UDP redirigé vers 10.0.50.10 (VPN). À faire sur la box, pas sur le routeur ; noter l'état de départ (section 1).
- [ ] Services installés et configurés, chacun avec son adresse du plan (`04-adressage.md`). Pour chaque service : installé et joignable depuis sa zone.
  - [ ] WireGuard (10.0.50.10)
  - [ ] Honeypot Cowrie (10.0.50.20)
  - [ ] SSO / 2FA
  - [ ] Vaultwarden
  - [ ] Restic
  - [ ] Syslog (10.0.40.13)
  - [ ] Prometheus et Grafana (10.0.40.14)
  - [ ] ntfy
  - [ ] Suricata
  - [ ] Kali (VM, 10.0.10.11)
  - [ ] Samba et Jellyfin (10.0.10.20 et 10.0.10.21, PC fixe)
  - [ ] Pi-hole (à trancher)
- [ ] Disque de sauvegarde Restic choisi et branché (S19 et S20 en dépendent).
- [ ] Décisions « à trancher » tranchées et reportées dans `05-regles.md` : Pi-hole et DNS par zone ; règles 7, 8, 11, 16, 17 et 18 ; services ouverts aux invités (salon). Samba et Jellyfin sont déjà figés (D1, D4).
- [ ] Critères S1 à S22 relus et validés par l'utilisateur (conserver, modifier ou supprimer), avec les modifications reportées dans `06-tests.md`.
- [ ] Sniffer : noté comme non branché (limite L3, `07-limites.md`) ; les tests S12 et S17 se limitent au lab isolé jusque-là.
- [ ] Maquette Packet Tracer (routeur 2911, switch 2960) relue et sans erreur de config, pour que la logique des VLAN soit déjà validée avant le matériel.

## 1. Avant de toucher au câblage

- [ ] Relever l'adresse de la box avec `ipconfig` : adresse, masque et passerelle d'un poste branché sur le réseau familial.
- [ ] Comparer à 10.0.0.0/16 : aucun chevauchement. En cas de chevauchement, choisir un autre bloc 10.y.0.0/16 et reporter le changement dans `04-adressage.md` avant de continuer.
- [ ] Noter l'adresse relevée **hors dépôt** (jamais dans les fichiers publiés, S22).
- [ ] Sauvegarder la configuration existante : box (export ou captures d'écran des redirections et du DHCP), routeur et switch s'ils ont déjà une config (`show running-config`, `/export`).
- [ ] Noter l'état de départ de la box : mode (routeur attendu, double NAT), redirections de ports, DHCP.
- [ ] Prévoir le retour arrière (section 6) : câble ou poste de secours, config de départ à portée de main.

## 2. Câblage (sans le point d'accès)

- [ ] Câbler selon le plan de branchement : box vers `ether1` du routeur (WAN) ; `ether2` du routeur vers le port 1 du switch (trunk) ; PC fixe sur le port 2 (VLAN 10, 2 adresses MAC : PC fixe et VM Kali) ; poste filaire sur le port 3 (VLAN 20) ; ports 5 et 6 (VLAN 30, salon) ; port 7 (VLAN 50, vestibule : VPN et honeypot) ; chambre forte sur le port 8 (VLAN 40).
- [ ] **Ne pas brancher le point d'accès** (port 4, trunk 20, 30, 99) : il se branche à l'étape 3, après la configuration du switch.
- [ ] Ports libres éventuels : désactivés (shutdown). Le switch réel de 8 ports n'en a aucun (ports 1 à 8 tous attribués) ; la maquette désactive les ports 9 à 24.
- [ ] Vérifier chaque lien physique (voyants).

## 3. Application des configurations

- [ ] Switch : appliquer `switch-2960-packet-tracer.txt` (ou équivalent sur le switch réel), en remplaçant `CHANGE-ME` sur l'équipement (enable secret, mot de passe de l'utilisateur `admin`).
- [ ] Switch : `show vlan brief` et `show interfaces trunk` conformes au plan.
- [ ] Routeur : appliquer `routeur-mikrotik-routeros.rsc` (matériel réel) ou `routeur-2911-packet-tracer.txt` (maquette), en remplaçant `CHANGE-ME` sur l'équipement.
- [ ] Routeur : adresses .1 présentes, adresse WAN reçue de la box, route par défaut.
- [ ] Depuis le PC admin (VLAN 10) : `ping 10.0.99.1` (routeur) et `ping 10.0.99.2` (switch) répondent.
- [ ] PC fixe : adresse 10.0.10.10 ; Samba (10.0.10.20) et Jellyfin (10.0.10.21) en adresses fixes, sans réservation DHCP.
- [ ] **Seulement maintenant** : brancher le point d'accès sur le port 4 du switch.
- [ ] Point d'accès : régler l'adresse de gestion 10.0.99.3 en VLAN 99 (voir `point-acces-tl-ea225.md`, menus à confirmer).

## 4. Tests de base

- [ ] Wi-Fi niveau 1 : un appareil se connecte au point d'accès, sans VLAN.
- [ ] Wi-Fi VLAN : SSID postes obtient 10.0.20.x, SSID salon obtient 10.0.30.x.
- [ ] Un poste filaire du VLAN 10 obtient une adresse du pool 10.0.10.100-199 et joint Internet.

## 5. Tests de sécurité, dans l'ordre

Pour chaque test : lancer, copier la **sortie réelle** dans `06-tests.md`, puis changer le statut.

- [ ] S1 : une seule redirection sur la box (port VPN)
- [ ] S2 : règle de refus finale présente, refus visible dans les logs
- [ ] S3 : salon, Internet seulement
- [ ] S4 : postes, services utiles seulement
- [ ] S5 : vestibule, aucun accès interne
- [ ] S6 : VLAN 99 inaccessible depuis 20 et 30, accessible depuis 10
- [ ] S7 : chambre forte, admin seulement
- [ ] S8 : admin atteint le routeur et le serveur de services
- [ ] S9 : trunk et ports du switch conformes (port 2 VLAN 10 avec 2 MAC, port 4 en trunk VLAN 20, 30, 99, ports 5 et 6 VLAN 30, port 7 VLAN 50)
- [ ] S10 : la maison n'a aucune route vers les VLAN
- [ ] S11 : accès vérifié (2FA, clé SSH)
- [ ] S12 : trafic sensible chiffré
- [ ] S13 : modification détectée
- [ ] S14 : supervision limitée aux deux cibles (windows_exporter configuré sur 9100), port 9100 fermé ailleurs
- [ ] S15 : alerte ntfy reçue
- [ ] S16 : refus reçus sur Syslog
- [ ] S17 : intrusion de test détectée (lab isolé)
- [ ] S18 : services annoncés joignables
- [ ] S19 : sauvegarde planifiée visible
- [ ] S20 : restauration vérifiée (hash identiques)
- [ ] S21 : documents à jour
- [ ] S22 : aucun secret réel dans le dépôt ni dans le vault

## 6. Consigner et conclure

- [ ] Coller chaque sortie réelle dans `06-tests.md` (commande tapée et résultat).
- [ ] Remplacer « non testé » par « réussi », « partiel » ou « échec » uniquement pour les tests réellement exécutés.
- [ ] Reporter les valeurs réelles retenues (relevé de la box) dans `04-adressage.md`, sans publier l'adresse de la box.
- [ ] Mettre à jour `05-regles.md` pour les lignes « à trancher » décidées.
- [ ] Sauvegarder les configurations finales **hors dépôt** (elles contiennent des secrets).

## 7. Retour arrière

À déclencher si le réseau familial est coupé et que le problème n'est pas réglé rapidement.

- [ ] Débrancher le routeur Sentinelle de la box (ether1) : le réseau familial reprend sans lui.
- [ ] Rebrancher les appareils de la maison directement sur la box, comme à l'état de départ.
- [ ] Si la box a été modifiée (redirection, DHCP, mode) : rétablir les valeurs notées à l'étape 1.
- [ ] Restaurer les configurations de départ du routeur et du switch si besoin.
- [ ] Noter la cause et le symptôme exact dans `06-tests.md` avant de reprendre.
