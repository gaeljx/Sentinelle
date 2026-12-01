# 07 - Limites connues

Statut : **en cours, rien n'est configuré ni testé sur matériel réel ; maquette Packet Tracer en cours de test, voir docs/06-tests.md**. Ce fichier liste ce qui limite le projet ou ses tests aujourd'hui.

Liens : [Règles](05-regles.md) · [Tests](06-tests.md) · [Décisions](03-decisions.md) · [Adressage](04-adressage.md)

| # | Limite | Conséquence | Critères ou fichiers touchés | Suite prévue |
|---|---|---|---|---|
| L1 | **Double NAT** : la box reste en mode routeur (D1) | Deux niveaux de NAT ; la box doit rediriger le port VPN vers l'adresse WAN du routeur, qui le redirige vers le vestibule ; vérification de l'entrée unique plus délicate | T1, T10 | Passage en bridge envisagé plus tard : Sentinelle deviendrait routeur de bordure. Date : à trancher |
| L2 | **Wi-Fi VLAN pas touché en maquette** | Le multi-SSID vers VLAN (postes, salon) ne peut pas être validé en Packet Tracer | T3, T4, T6 | Test sur matériel réel une fois le point d'accès reçu (point d'accès configuré en direct sur un PC, puis SSID postes vers VLAN 20) |
| L3 | **Sniffer non branché** | Pas de capture réelle sur le réseau ; vérification du chiffrement limitée au lab | T12, T17 | Branchement plus tard, pour les tests |
| L4 | **Vieux PC non tranché** : système non fixé (voir `01-contexte.md`), Windows ou Linux (`09-supervision.md` suppose Linux) ; nombre de ports Ethernet et RAM (8 Go) à relever | Rôle de serveur de services non confirmé ; mini PC (2 ports, 16 Go) en option | T7, T14, T18 ; D7 | Relever ports et RAM, puis choisir vieux PC ou mini PC ; aligner les deux documents |
| L5 | **Pi-hole non placé** | Le DNS par zone n'est pas défini ; aucune règle DNS écrite | `05-regles.md` | Décision 4 : probablement le serveur de services, à confirmer |
| L6 | **Adressage validé, non confronté à la box** | Plan validé pour la maquette, à confronter à l'adresse réelle de la box ; ports de plusieurs règles encore à compléter | `04-adressage.md`, `05-regles.md`, T3 à T10 | Relever l'adresse de la box, appliquer la règle de bloc de `04-adressage.md` |
| L7 | **Packet Tracer ne remplace pas le matériel réel** | La maquette (routeur 2911, switch 2960, box et réseau familial volontairement hors maquette) valide la logique des VLAN, pas les fonctions de RouterOS, Suricata, WireGuard, Cowrie, Restic ni les performances | Tous | Maquette d'abord, puis matériel, puis remplacer « pas touché » par des sorties réelles |
| L8 | **VLAN 50 et 99 sans machine en maquette ; VLAN 40 : machine prévue sur Fa0/8, pas encore branchée** | Les règles d'isolation du vestibule et de la gestion ne sont pas vérifiables en maquette ; la chambre forte (VLAN 40) attend sa machine sur Fa0/8. Le VLAN 50 a maintenant un port physique prévu (port 7 du switch réel) ; le VLAN 99 passe par le trunk du point d'accès | T5, T6 | Ajouter une machine par VLAN dans la maquette ; brancher la machine du vestibule sur le port 7 |
| L9 | **VLAN natif 999 : testé sur Fa0/1 en maquette (2026-11-29), pas sur Fa0/4** | Fa0/4 (point d'accès) n'est pas testé : pas d'AP en maquette | T9 | Brancher l'AP sur Fa0/4 et vérifier `show interfaces trunk` ; le ping routeur-switch passe (voir `06-tests.md`) |

## Autres points ouverts

- Services ouverts aux invités (salon) : à trancher.
- Samba et Jellyfin : sur le PC fixe, zone admin (VLAN 10), adresses fixes, décisions D8.1 et D8.4.
- Nom du VLAN 40 : « CHAMBRE-FORTE » dans le switch et la maquette, à confirmer. Contenu définitif du VLAN 50 (VPN, honeypot) : à trancher.
- Disque dédié à la sauvegarde : à choisir (T19, T20).
- Supervision limitée au PC fixe et au serveur de services : le reste est hors périmètre, par choix.
- Appareils de la famille et réseau familial : hors périmètre, non gérés.

## À vérifier sur Packet Tracer

Points non corrigés, à vérifier lors des tests (liste L10 à L19 de l'audit).

- **L10** : switch et routeur utilisent maintenant `crypto key generate rsa general-keys modulus 2048`. Packet Tracer peut poser la question du nombre de bits et avaler la ligne suivante au collage : à vérifier au collage.
- **L11** : switch (`switchport nonegotiate`). Confirmé sur Fa0/1 le 2026-11-29 (Negotiation Off, natif 999) ; Fa0/4 à refaire avec l'AP. Capture historique : `S9-switch-fa0-4` (natif 1).
- **L12** : routeur 2911 (`ip nat inside source static udp ... interface Gi0/1 51820`). Correct en IOS réel, prise en charge par Packet Tracer à confirmer.
- **L13** : routeur 2911 (messages `%SEC-6-IPACCESSLOGP`). Packet Tracer ne les produit peut-être pas sans un Server-PT en syslog. Les compteurs `show access-lists` sont confirmés (T2, T3).
- **L14** : switch et `02-architecture.md`. `AccessPoint-PT` n'étiquette pas les VLAN : Wi-Fi vers VLAN 20 et 30 non testable en maquette. `show interfaces trunk` ne liste Fa0/4 qu'avec un équipement relié (confirmé pour Fa0/1 le 2026-11-29 avec natif 999 ; Fa0/4 à refaire avec l'AP) ; `Vlan99` n'est « up » qu'avec un port actif dans le VLAN 99.
- **L15** : routeur 2911 (`ip dns server`). Pas de relais vers le DNS de la box dans Packet Tracer ; tester avec des adresses IP.
- **L16** : routeur 2911 (réservations `host` dans les plages exclues). OK en IOS réel, à confirmer en Packet Tracer.
- **L17** : `.rsc` (`connection-nat-state=dstnat`, `discover-interface-list=none`, `mac-server ... allowed-interface-list=none`). Valides en RouterOS 7 ; comportement de l'import après une erreur à confirmer sur le matériel.
- **L18** : `point-acces-tl-ea225.md` (noms de menus, isolation des clients, WPA3 sur EAP225). Déjà marqués « à confirmer » dans le fichier.
- **L19** : routeur 2911 (ACL sans état sur les réponses UDP de la chambre forte ou de la gestion vers l'admin : Pi-hole, NTP, syslog). Sans effet tant que ces services ne sont pas installés.

## Rappel

Aucun élément du projet n'est configuré ni testé sur matériel réel à ce jour (maquette Packet Tracer en cours de test, voir docs/06-tests.md). Tout test d'intrusion reste limité à un lab isolé appartenant à l'utilisateur.
