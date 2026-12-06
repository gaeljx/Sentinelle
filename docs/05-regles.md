# 05 - Règles de pare-feu et de routage

Statut : **en cours, rien n'est configuré ni testé sur matériel réel ; maquette Packet Tracer en cours de test, voir docs/06-tests.md**. Les règles ci-dessous décrivent l'intention. Dans la maquette Packet Tracer, les règles sont appliquées ; voir docs/06-tests.md. Sur matériel réel, rien n'est appliqué.

Liens : [Architecture](02-architecture.md) · [Décisions](03-decisions.md) · [Adressage](04-adressage.md) · [Tests](06-tests.md) · [Limites](07-limites.md)

## 0. Correspondance zone, plage (plan validé, voir `04-adressage.md`)

| Zone | VLAN | Plage | Passerelle | Adresses citées dans les règles |
|---|---|---|---|---|
| Gestion | 99 | 10.0.99.0/24 | 10.0.99.1 | routeur .1, switch .2, point d'accès .3 |
| Admin | 10 | 10.0.10.0/24 | 10.0.10.1 | PC fixe .10, Samba .20 et Jellyfin .21 en adresses fixes (PC fixe, port 2 du switch, 2 MAC) ; Kali .11 en réservation par adresse MAC |
| Postes | 20 | 10.0.20.0/24 | 10.0.20.1 | portable et téléphone : réservations à définir (aucune en maquette) |
| Salon (invités gérés) | 30 | 10.0.30.0/24 | 10.0.30.1 | DHCP .100 à .199 |
| Chambre forte | 40 | 10.0.40.0/24 | 10.0.40.1 | SSO .10, Vaultwarden .11, Restic .12, Syslog .13, Grafana et Prometheus .14, ntfy .15, CrowdSec .16, Suricata .17 (à trancher), Node Exporter .18 (validé) |
| Vestibule (DMZ) | 50 | 10.0.50.0/24 | 10.0.50.1 | VPN WireGuard .10 (51820/UDP), honeypot .20 ; port 7 du switch (2 MAC) |
| Maison | aucun | hors plan (non gérée) | box | adresse WAN du routeur reçue de la box, hors du bloc interne |

Les principes de la section 1 ne changent pas : les adresses du tableau ci-dessus s'y appliquent. Port VPN retenu : 51820/UDP (valeur proposée et retenue). Valeurs validées pour la maquette, à reporter après relevé de la box.

**Règle de bloc** : Le bloc par défaut est 10.0.0.0/16. Si l'adresse de la box est dans 10.0.0.0/8, on choisit un autre bloc 10.y.0.0/16 qui ne contient pas l'adresse de la box (par exemple 10.77.0.0/16), on remplace 10.0 partout par 10.y, et on refait les listes de refus. Une seule règle, pas d'exception.

## 1. Principes

| Principe | Statut |
|---|---|
| **Deny by default** : tout flux non autorisé est bloqué et journalisé. | en cours (maquette : refus vérifiés pour T2 à T7 ; Internet et journalisation à tester sur matériel) |
| **Invités (VLAN 30)** : Internet uniquement, donc aussi **aucun accès au réseau de la maison** (réseaux privés de la box : 192.168.0.0/16, 172.16.0.0/12, 10.0.0.0/8 hors du bloc interne). Le reste s'ouvre au cas par cas, documenté. | en cours (maquette : refus vérifiés pour T2 à T7 ; Internet et journalisation à tester sur matériel) |
| **Entrée unique** : seul le port VPN est ouvert depuis Internet. La box redirige 51820/UDP vers l'adresse WAN du routeur Sentinelle ; le routeur redirige ensuite vers 10.0.50.10 (vestibule, VLAN 50). | pas touché |
| **Vestibule (VLAN 50)** : aucun accès vers les zones internes. | en cours (maquette : T5 réussi ; à tester sur matériel) |
| **Gestion (VLAN 99)** : jamais accessible depuis le Wi-Fi, le salon (30) ou les postes (20). Accès depuis l'admin (VLAN 10) uniquement. | en cours (maquette : T6 réussi pour le SSH seulement ; Winbox et web hors maquette) |
| **Chambre forte (VLAN 40)** : accessible depuis l'admin (VLAN 10) uniquement. | en cours (maquette : T7 réussi ; à tester sur matériel) |
| **Maison (hors VLAN)** : réseau familial non géré par Sentinelle. Aucune route de la maison vers les VLAN Sentinelle. | pas touché |

## 2. Zones

| VLAN | Zone | Rôle dans les règles |
|---|---|---|
| VLAN 10 | Admin | Seule zone d'administration (routeur, VLAN 99, chambre forte) |
| VLAN 20 | Postes | Services utiles seulement (liste à compléter) |
| VLAN 30 | Salon (invités gérés) | Internet seulement |
| VLAN 40 | Chambre forte | Services internes, admin uniquement |
| VLAN 50 | Vestibule (DMZ) | Point d'entrée VPN, honeypot ; isolé des zones internes |
| VLAN 99 | Gestion | Interfaces du routeur et du switch |
| aucun | Maison | Hors périmètre, non gérée |

## 3. Tableau source, destination, action, journalisation

Légende : **autoriser** (prévu par les sources), **refuser** (prévu par les sources), **à trancher** (les sources ne disent rien), **CHOIX D'EXEMPLE** (valeur la plus sûre posée pour le test, à confirmer ou changer). Les ports sont à compléter ; plan d'adressage validé, voir `04-adressage.md`.

| # | Source | Destination | Action | Journalisation | Origine |
|---|---|---|---|---|---|
| R1 | Internet | Port VPN (WireGuard) : box vers adresse WAN du routeur, puis routeur vers 10.0.50.10 (vestibule, 50) | autoriser | à trancher | entrée unique, T1 |
| R2 | Internet | tout autre port ou zone | refuser | oui (deny by default) | deny by default, T1 |
| R3 | Maison | VLAN 10, 20, 30, 40, 50, 99 | refuser | oui (deny by default) | T10 |
| R4 | VLAN 10 Admin | Routeur | autoriser | à trancher | T8 |
| R5 | VLAN 10 Admin | Serveur de services (VLAN 40) | autoriser | à trancher | T7, T8 |
| R6 | VLAN 10 Admin | VLAN 99 (routeur, switch) | autoriser | à trancher | T6 |
| R7 | VLAN 10 Admin | Internet | autoriser (CHOIX D'EXEMPLE) | à trancher | non précisé |
| R8 | VLAN 10 Admin | VLAN 20, 30, 50 | refuser, sauf SSH (22) et port 2222 vers le VLAN 50 (CHOIX D'EXEMPLE) | à trancher | non précisé |
| R9 | VLAN 20 Postes | Services utiles | à trancher : liste vide par défaut (aucun service). Exception en place : DNS (53) vers le routeur (`ACL-V20-IN`) | à trancher | T4 |
| R10 | VLAN 20 Postes | VLAN 10, 40, 99 | refuser | oui (deny by default) | T4, T6, T7 |
| R11 | VLAN 20 Postes | Internet | autoriser (CHOIX D'EXEMPLE) | à trancher | non précisé |
| R12 | VLAN 30 Salon | Internet | autoriser | à trancher | invités, T3 |
| R13 | VLAN 30 Salon | Services ouverts au cas par cas | à trancher (aucun par défaut). Exception en place : DNS (53) vers le routeur (`ACL-V30-IN`) | à trancher | invités, T3 |
| R14 | VLAN 30 Salon | VLAN 10, 20, 40, 50, 99 | refuser | oui (deny by default) | T3, T6, T7 |
| R14 bis | VLAN 30 Salon (et VLAN 20 Postes) | Réseaux privés de la box : 192.168.0.0/16, 172.16.0.0/12, 10.0.0.0/8 hors du bloc interne | refuser, placé en tête des listes, avant la règle d'accès à Internet | oui (deny by default) | invités |
| R15 | VLAN 50 Vestibule | VLAN 10, 20, 30, 40, 99 | refuser | oui (deny by default) | vestibule, T5 |
| R16 | VLAN 50 Vestibule | Internet (réponses VPN, mises à jour) | autoriser les réponses du VPN seulement (CHOIX D'EXEMPLE) | à trancher | non précisé |
| R17 | Accès VPN établi | Zones internes accessibles après connexion | refuser : aucun accès (CHOIX D'EXEMPLE) | à trancher | non précisé |
| R18 | VLAN 40 Chambre forte | Internet | refuser : aucun accès (CHOIX D'EXEMPLE) | à trancher | non précisé |
| R19 | Routeur, pare-feu | Syslog (VLAN 40), journaux dont les refus | autoriser | sans objet | T16 |
| R20 | Prometheus | PC fixe et serveur de services, port 9100 | autoriser : PC fixe par le routeur ; Node Exporter 10.0.40.18 dans le même VLAN, sans passage par le routeur | à trancher | T14 |
| R21 | Toute autre zone | Port 9100 | refuser | oui (deny by default) | T14 |
| R22 | Toute autre zone | Toute autre destination | refuser | oui (deny by default) | deny by default |

La R22 est la dernière de la chaîne : refus avec journalisation (T2).

## 4. Points d'attention sur le routage

- **Routage inter-VLAN** : porté par le routeur (trunk sur le port 1 du switch, tous les VLAN). Le pare-feu s'applique à ce niveau.
- **Box en mode routeur** : double NAT (bridge envisagé plus tard, voir `07-limites.md`). Seul le port VPN est redirigé : la box le redirige vers l'adresse WAN du routeur Sentinelle, puis le routeur le redirige vers 10.0.50.10 (vestibule).
- **Admin vers la box** : refusé par défaut dans les exemples (la box est dans les réseaux privés refusés) ; un permit explicite vers sa page d'administration est écrit en commentaire, désactivé.
- **Maison** : hors VLAN, non gérée. Le sens Sentinelle vers maison n'est pas précisé : à trancher.
- **Services Samba et Jellyfin** : sur le PC fixe, zone admin (VLAN 10), adresses fixes, décisions D8.1 et D8.4. Les R9 et R10 en dépendent.
- **Pi-hole** : emplacement non tranché, donc le DNS par zone n'est pas encore une règle. En attendant, les clients des VLAN 10, 20 et 30 interrogent le routeur (DNS provisoire), qui relaie vers le DNS appris de la box ; la chambre forte (VLAN 40) peut aussi interroger le routeur.
- **DHCP** : porté par le routeur, une plage par zone, voir section 0.

## 5. Ce qui reste à compléter

- Plages validées (voir section 0) ; reste à compléter : adresses MAC des réservations, Pi-hole.
- Liste des « services utiles » du VLAN 20 et des exceptions du VLAN 30.
- Journalisation des flux autorisés (volume de logs, niveau).
- Lignes marquées « à trancher » du tableau ci-dessus.

Tests associés : `06-tests.md` (T1 à T22). Tout test se fait dans un lab isolé appartenant à l'utilisateur.
