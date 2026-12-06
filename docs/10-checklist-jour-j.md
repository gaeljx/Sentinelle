# 10 - Checklist du jour du branchement

Statut : **pas touché**. À suivre dans l'ordre, case par case. Les valeurs de [Adressage](04-adressage.md) sont validées pour la maquette ; ce jour sert à les confronter au réseau réel.

Liens : [Adressage](04-adressage.md) · [Règles](05-regles.md) · [Tests](06-tests.md) · [Limites](07-limites.md) · [Exemples de configuration](../configs/README.md)

> Aucune attaque ni test d'intrusion sur la box ou le réseau familial. Les tests offensifs restent dans un lab isolé. Sur le réseau réel : vérifications de ses propres équipements.

## 0. Prérequis (avant tout branchement)

- [ ] **Définir le mot de passe admin sur le routeur** (saisi sur l'équipement, jamais dans le dépôt).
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
- [ ] Disque de sauvegarde Restic choisi et branché (T19 et T20 en dépendent).
- [ ] Choix d'exemple posés dans `05-regles.md` pour les R7, R8, R11, R16, R17 et R18 (CHOIX D'EXEMPLE) : à confirmer ou changer. Restent à trancher : Pi-hole et DNS par zone, services ouverts aux invités (salon). Samba et Jellyfin sont figés (D8.1, D8.4).
- [ ] Critères T1 à T22 relus et validés par l'utilisateur (conserver, modifier ou supprimer), avec les modifications reportées dans `06-tests.md`.
- [ ] Sniffer : noté comme non branché (limite L3, `07-limites.md`) ; les tests T12 et T17 se limitent au lab isolé jusque-là.
- [ ] Maquette Packet Tracer (routeur 2911, switch 2960) : configs appliquées. Tests T4, T5, T6 (SSH) et T7 réussis en maquette ; T2, T3, T8 et T9 en cours (Internet et journalisation non testables en maquette). Non cochée : Fa0/4 avec l'AP (voir L9), serveur de services (T8).

## 1. Avant de toucher au câblage

- [ ] Noter l'état de départ de la box **avant toute modification** : mode (routeur attendu, double NAT), redirections de ports, DHCP, baux.
- [ ] Sauvegarder la configuration existante : box (export ou captures d'écran des redirections et du DHCP), routeur et switch s'ils ont déjà une config (`show running-config`, `/export`).
- [ ] Relever l'adresse de la box avec `ipconfig` : adresse, masque et passerelle d'un poste branché sur le réseau familial.
- [ ] Règle de bloc : Le bloc par défaut est 10.0.0.0/16. Si l'adresse de la box est dans 10.0.0.0/8, on choisit un autre bloc 10.y.0.0/16 qui ne contient pas l'adresse de la box (par exemple 10.77.0.0/16), on remplace 10.0 partout par 10.y, et on refait les listes de refus. Une seule règle, pas d'exception. Reporter le changement dans `04-adressage.md` avant de continuer.
- [ ] Noter l'adresse relevée **hors dépôt** (jamais dans les fichiers publiés, T22).
- [ ] Prévoir le retour arrière (section 7) : câble ou poste de secours, config de départ à portée de main.

## 2. Configurations (hors branchement à la box)

Switch, routeur et point d'accès se configurent **sans être reliés à la box**.

- [ ] Switch : appliquer `switch-2960-packet-tracer.txt` (ou équivalent sur le switch réel), en remplaçant `CHANGE-ME` sur l'équipement (enable secret, mot de passe de l'utilisateur `admin`).
- [ ] Switch : `show vlan brief` et `show interfaces trunk` conformes au plan.
- [ ] Vérifier VLAN natif 999 sur Fa0/1 et Fa0/4 (`show interfaces trunk`) et sur la sous-interface Gi0/0.999 du routeur (`encapsulation dot1Q 999 native`, pas sur Gi0/0).
- [ ] Routeur : appliquer `routeur-mikrotik-routeros.rsc` (matériel réel) ou `routeur-2911-packet-tracer.txt` (maquette), en remplaçant `CHANGE-ME` sur l'équipement. MikroTik : suivre la procédure d'installation et de secours en tête du `.rsc` (remise à zéro à la main, import depuis ether3 ou depuis le port 2 du switch).
- [ ] Routeur 2911 (maquette) : taper d'abord le bloc « À taper avant de recoller » en tête du fichier (suppression des listes d'accès, pour éviter les doublons), puis coller le reste. Packet Tracer refuse le mot-clé `log` : les refus ne sont pas journalisés dans la maquette (L13).
- [ ] Routeur : ne pas désactiver ether3 à ether5 ni le MAC-Winbox avant d'avoir validé l'accès SSH ou Winbox depuis le VLAN 10.
- [ ] Routeur : adresses .1 présentes (`/ip address print` ou `show ip interface brief`) ; l'adresse WAN n'est pas encore attendue.
- [ ] Point d'accès : configuré **en direct sur un PC** (adresse d'usine, SSID postes vers VLAN 20, SSID salon vers VLAN 30, adresse de gestion 10.0.99.3 en VLAN 99), avant tout branchement sur le switch (voir `point-acces-tl-ea225.md`, menus à confirmer).

## 3. Câblage, adresse WAN et redirection

- [ ] Câbler selon le plan de branchement, **sans le point d'accès et sans la box** : `ether2` du routeur vers le port 1 du switch (trunk) ; PC fixe sur le port 2 (VLAN 10, 2 adresses MAC : PC fixe et VM Kali) ; poste filaire sur le port 3 (VLAN 20) ; ports 5 et 6 (VLAN 30, salon) ; port 7 (VLAN 50, vestibule : VPN et honeypot, 2 MAC) ; chambre forte sur le port 8 (VLAN 40).
- [ ] Ports libres éventuels : désactivés (shutdown). Le switch réel de 8 ports n'en a aucun (ports 1 à 8 tous attribués ; le port 4 est le trunk du point d'accès, branché à la section 4) ; la maquette désactive les ports 9 à 24.
- [ ] Vérifier chaque lien physique (voyants).
- [ ] PC fixe : adresses fixes 10.0.10.10, 10.0.10.20 (Samba) et 10.0.10.21 (Jellyfin), sans réservation DHCP.
- [ ] Depuis le PC admin (VLAN 10) : `ping 10.0.99.1` (routeur) et `ping 10.0.99.2` (switch) répondent.
- [ ] **Ensuite** : brancher la box sur `ether1` du routeur (WAN).
- [ ] Routeur : adresse WAN reçue de la box et route par défaut présentes (`/ip address print`, `/ip route print`).
- [ ] Box : réserver le bail WAN pour l'adresse MAC de `ether1` du routeur, pour que l'adresse WAN ne change pas.
- [ ] Box : rediriger 51820/UDP vers l'**adresse WAN du routeur** (et non vers 10.0.50.10) ; le routeur transmet ensuite au VPN du vestibule. Sur le 2911, la ligne `ip nat inside source static udp 10.0.50.10 51820 <ADRESSE-WAN> 51820` est en commentaire dans le fichier : la compléter avec l'adresse WAN reçue (Packet Tracer refuse la forme avec `interface`). Noter l'état de la box avant la modification (section 1).

## 4. Point d'accès et tests de base

- [ ] **Seulement maintenant** : brancher le point d'accès (déjà configuré) sur le port 4 du switch.
- [ ] SSID postes vers VLAN 20 : un appareil se connecte et obtient 10.0.20.x (aucun trafic sans étiquette ne passe sur le port 4).
- [ ] SSID salon vers VLAN 30 : un appareil obtient 10.0.30.x.
- [ ] Un poste filaire du VLAN 20 (port 3) obtient une adresse du pool 10.0.20.100-199 et joint Internet.

## 5. Tests de sécurité, dans l'ordre

Pour chaque test : lancer, copier la **sortie réelle** dans `06-tests.md`, puis changer le statut.

- [ ] T1 : une seule redirection sur la box (port VPN), posée à la section 3
- [ ] T2 : règle de refus finale présente, refus visible dans les logs
- [ ] T3 : salon, Internet seulement
- [ ] T4 : postes, services utiles seulement
- [ ] T5 : vestibule, aucun accès interne
- [ ] T6 : VLAN 99 inaccessible depuis 20 et 30, accessible depuis 10
- [ ] T7 : chambre forte, admin seulement
- [ ] T8 : admin atteint le routeur et le serveur de services
- [ ] T9 : trunk et ports du switch conformes (port 2 VLAN 10 avec 2 MAC, port 4 en trunk VLAN 20, 30, 99, ports 5 et 6 VLAN 30, port 7 VLAN 50 avec 2 MAC)
- [ ] T10 : la maison n'a aucune route vers les VLAN
- [ ] T11 : accès vérifié (2FA, clé SSH)
- [ ] T12 : trafic sensible chiffré
- [ ] T13 : modification détectée
- [ ] T14 : supervision limitée aux deux cibles (windows_exporter configuré sur 9100), port 9100 fermé ailleurs
- [ ] T15 : alerte ntfy reçue
- [ ] T16 : refus reçus sur Syslog
- [ ] T17 : intrusion de test détectée (lab isolé)
- [ ] T18 : services annoncés joignables
- [ ] T19 : sauvegarde planifiée visible
- [ ] T20 : restauration vérifiée (hash identiques)
- [ ] T21 : documents à jour
- [ ] T22 : aucun secret réel dans le dépôt ni dans le vault

## 6. Consigner et conclure

- [ ] Coller chaque sortie réelle dans `06-tests.md` (commande tapée et résultat).
- [ ] Remplacer « pas touché » par « réussi », « en cours » ou « échec » uniquement pour les tests réellement exécutés.
- [ ] Reporter les valeurs réelles retenues (relevé de la box) dans `04-adressage.md`, sans publier l'adresse de la box.
- [ ] Mettre à jour `05-regles.md` pour les lignes « à trancher » décidées.
- [ ] Sauvegarder les configurations finales **hors dépôt** (elles contiennent des secrets).

## 7. Retour arrière

À déclencher si le réseau familial est coupé et que le problème n'est pas réglé rapidement.

- [ ] Débrancher le routeur Sentinelle de la box (ether1) : le réseau familial reprend sans lui.
- [ ] Rebrancher les appareils de la maison directement sur la box, comme à l'état de départ.
- [ ] Si la box a été modifiée (redirection, DHCP, mode) : rétablir les valeurs notées à l'étape 1.
- [ ] Restaurer les configurations de départ du routeur et du switch si besoin.
- [ ] Routeur MikroTik inaccessible (accès perdu après import) : brancher un PC sur ether3 (Winbox par adresse MAC, resté actif tant que l'accès n'est pas validé) ; sinon console, ou remise à zéro (`/system reset-configuration no-defaults=yes skip-backup=yes`) puis réimport depuis ether3, comme décrit en tête du `.rsc`.
- [ ] Switch inaccessible : console, remise à la configuration de départ sauvegardée à la section 1.
- [ ] Box : supprimer la redirection 51820/UDP et la réservation du bail WAN ajoutées à la section 3.
- [ ] Noter la cause et le symptôme exact dans `06-tests.md` avant de reprendre.
