# Plan d'adressage

Statut : **plan figé pour la maquette et les exemples (décision de l'utilisateur, 2026-11-28). Valeurs réelles à reporter après relevé de la box.** Rien n'est configuré ni testé sur matériel. L'adresse réelle de la box est inconnue (à relever avec `ipconfig`) : le plan doit être confronté à cette adresse avant toute configuration réelle. Les mentions « proposé, à valider » plus bas sont conservées pour mémoire : les valeurs sont figées pour la maquette, pas encore confirmées sur le réseau réel.

Liens : [Architecture](02-architecture.md) · [Décisions](03-decisions.md) · [Règles](05-regles.md) · [Limites](07-limites.md) · [Exemples de configuration](../configs/README.md) · [Checklist du jour J](10-checklist-jour-j.md)

## Le plan en bref

| Zone | VLAN | Plage | Passerelle | Ce qui s'y trouve |
|---|---|---|---|---|
| Admin | 10 | 10.0.10.0/24 | 10.0.10.1 | PC fixe, Kali, Samba, Jellyfin |
| Postes | 20 | 10.0.20.0/24 | 10.0.20.1 | Portable, téléphone |
| Salon (invités) | 30 | 10.0.30.0/24 | 10.0.30.1 | Appareils des invités |
| Chambre forte | 40 | 10.0.40.0/24 | 10.0.40.1 | Mots de passe, sauvegardes, journaux, supervision |
| Vestibule | 50 | 10.0.50.0/24 | 10.0.50.1 | VPN (seule entrée depuis Internet), leurre honeypot |
| Gestion | 99 | 10.0.99.0/24 | 10.0.99.1 | Routeur, switch, point d'accès |
| Natif des trunks | 999 | aucune | aucune | VLAN 999 : VLAN natif des trunks, sans adresse, sans port (décision 10) |

Le 3e chiffre de l'adresse est le numéro du VLAN : 10.0.**20**.15 est dans le VLAN 20. La passerelle est toujours en .1. Le bloc 10.0.0.0/16 est un choix simple.

## Détail (référence)

### Décisions figées

Les propositions sont gardées : elles deviennent les décisions pour la maquette et les exemples.

| # | Décision | Conséquence |
|---|---|---|
| D1 | **Samba (10.0.10.20) et Jellyfin (10.0.10.21) restent en VLAN 10** (zone admin). | Accès réservé à l'admin ; les postes (VLAN 20) n'y accèdent pas par défaut. Les adresses 10.0.20.20 et 10.0.20.21 ne sont pas utilisées. |
| D2 | **Le trunk du point d'accès est étendu au VLAN 99** pour sa gestion, en plus des VLAN 20 et 30. | Port 4 du switch : trunk VLAN 20, 30 et 99. Le point d'accès prend l'adresse fixe 10.0.99.3 en VLAN 99. Le plan de branchement de `06-tests.md` (S9) est aligné. |
| D3 | **Port 7 du switch en VLAN 50** (vestibule : VPN et honeypot). Le salon (VLAN 30) garde les ports 5 et 6. | Le VLAN 50 a un port physique prévu ; chaque zone du plan a un port. Le port 7 accepte **2 adresses MAC** (`maximum 2`) : le VPN et le honeypot. |
| D4 | **Samba et Jellyfin tournent sur le PC fixe** (VLAN 10, port 2). Le PC fixe est en **adresses fixes** : 10.0.10.10 (PC fixe), 10.0.10.20 (Samba), 10.0.10.21 (Jellyfin) ; aucune réservation DHCP pour le PC fixe. La VM Kali garde une réservation (.11) par adresse MAC. Le port 2 accepte **2 adresses MAC** (`maximum 2`) : PC fixe et VM Kali. | Les trois adresses fixes sont configurées sur la même interface du PC fixe ; le serveur de services n'est pas sur le trunk. |

### Plage retenue

Bloc **10.0.0.0/16** pour tout Sentinelle (proposé, à valider). Une zone = un /24, dont le **3e octet est le numéro du VLAN** : VLAN 20 donne 10.0.20.0/24. Les box utilisent en général 192.168.x.x, parfois 10.x.x.x.

**Règle de bloc** : Le bloc par défaut est 10.0.0.0/16. Si l'adresse de la box est dans 10.0.0.0/8, on choisit un autre bloc 10.y.0.0/16 qui ne contient pas l'adresse de la box (par exemple 10.77.0.0/16), on remplace 10.0 partout par 10.y, et on refait les listes de refus. Une seule règle, pas d'exception.

### Plages par zone

| Zone | VLAN | Plage (proposé, à valider) | Passerelle (proposé, à valider) | Attribution |
|---|---|---|---|---|
| Gestion (équipements réseau) | 99 | 10.0.99.0/24 | 10.0.99.1 (routeur) | Fixe |
| Admin | 10 | 10.0.10.0/24 | 10.0.10.1 | DHCP + réservation (Kali) ; adresses fixes pour le PC fixe, Samba et Jellyfin |
| Postes | 20 | 10.0.20.0/24 | 10.0.20.1 | DHCP |
| Salon (invités gérés) | 30 | 10.0.30.0/24 | 10.0.30.1 | DHCP |
| Vestibule (DMZ) | 50 | 10.0.50.0/24 | 10.0.50.1 | Fixe |
| Chambre forte | 40 | 10.0.40.0/24 | 10.0.40.1 | Fixe |

Côté WAN, le routeur Sentinelle reçoit son adresse de la box (client DHCP) : cette adresse dépend du réseau de la box, **inconnue à ce jour**. Elle n'appartient pas au bloc 10.0.0.0/16.

### Découpage interne de chaque plage (proposé, à valider)

| VLAN | Passerelle | Fixes (infrastructure, services) | Réservations DHCP | Pool DHCP dynamique |
|---|---|---|---|---|
| 99 | .1 | .1 à .49 (routeur .1, switch .2, AP .3) | aucune | aucun |
| 10 | .1 | .2 à .9 (réservé infrastructure), .10 PC fixe, .20 Samba et .21 Jellyfin (adresses fixes sur le PC fixe) | .11 Kali (par adresse MAC) | .100 à .199 |
| 20 | .1 | aucune | à définir (aucune en maquette) | .100 à .199 |
| 30 | .1 | aucune | aucune | .100 à .199 |
| 40 | .1 | .10 à .49 | aucune | aucun |
| 50 | .1 | .10 à .49 | aucune | aucun |

Les plages .50 à .99 et .200 à .254 restent libres pour l'extension. Aucun DHCP dans les VLAN 40, 50 et 99 : adresses fixes uniquement. Une plage fixe, une réservation et un pool ne se recouvrent jamais.

### Adresses fixes par service

| Service | Zone | Adresse (proposé, à valider) | Port |
|---|---|---|---|
| VPN (WireGuard) | Vestibule | 10.0.50.10 | 51820/UDP (port par défaut WireGuard, retenu) |
| SSO / 2FA | Chambre forte | 10.0.40.10 | 443/TCP (proposé, à valider) |
| Vaultwarden | Chambre forte | 10.0.40.11 | 443/TCP (proposé, à valider) |
| Restic (sauvegardes) | Chambre forte | 10.0.40.12 | 8000/TCP (serveur REST Restic, proposé, à valider) |
| Syslog | Chambre forte | 10.0.40.13 | 514/UDP (proposé, à valider) |
| Node Exporter (serveur de services) | Chambre forte | adresse à fixer (absente du plan) | 9100/TCP (cible Prometheus, règle 20) |
| Grafana / Prometheus | Chambre forte | 10.0.40.14 | 3000/TCP (Grafana) et 9090/TCP (Prometheus), proposé, à valider |
| ntfy (alertes) | Chambre forte (proposé, à trancher) | 10.0.40.15 (proposé, à trancher) | port à trancher (ntfy doit être joignable depuis les clients d'alerte : règle à trancher) |
| CrowdSec | Chambre forte (proposé, à trancher) | 10.0.40.16 (proposé, à trancher) | port à trancher |
| Suricata | Chambre forte, si le serveur de services porte le miroir (proposé, à trancher) | 10.0.40.17 (proposé, à trancher ; sinon à trancher) | sans port (écoute du miroir SPAN) |
| Pi-hole (DNS) | à trancher (voir décision 4) | à trancher, aucune adresse fixée | 53 |
| Samba | PC fixe, zone admin (VLAN 10, décisions D1 et D4), adresse fixe | 10.0.10.20 | 445 |
| Jellyfin | PC fixe, zone admin (VLAN 10, décisions D1 et D4), adresse fixe | 10.0.10.21 | 8096 |
| Honeypot (Cowrie) | Vestibule | 10.0.50.20 | 2222 |

Notes (proposé, à valider) :
- Si le serveur de services est un seul PC, il porte plusieurs adresses (une par service) : la règle « une adresse par service » est respectée au prix d'alias réseau à configurer. Grafana et Prometheus partagent une ligne et une adresse, avec deux ports.
- windows_exporter (PC fixe, configuré sur le port 9100, voir `09-supervision.md`) et Node Exporter (serveur de services, port 9100) utilisent leurs adresses existantes, sans adresse dédiée.
- Note historique : l'alternative écartée (D1) était la zone postes, avec 10.0.20.20 et 10.0.20.21 en réservations DHCP.
- Port du VPN : 51820/UDP, retenu (point fermé).

### Règles

- Une adresse par service, jamais deux services sur la même adresse.
- Les plages des zones ne se chevauchent pas.
- Toute adresse fixe est notée ici avant d'être configurée.

### Choix retenus pour la proposition

| # | Retenu | Écarté | Avantage / inconvénient du retenu | Avantage / inconvénient de l'écarté | Pourquoi ici | Quand l'autre serait meilleur |
|---|---|---|---|---|---|---|
| C1 | Bloc 10.0.0.0/16 | 192.168.x.x ou 172.16.x.x | Aucun chevauchement tant que la règle de bloc est appliquée ; adresses moins familières | Familier ; risque fort de chevaucher la box et la maison (double NAT, L1) | Box inconnue et double NAT : éviter toute collision | Si la box est en 10.x.x.x : appliquer la règle de bloc (autre bloc 10.y.0.0/16) |
| C2 | Un /24 par VLAN, 3e octet = numéro du VLAN | Plages plus petites (/27, /28) | Lisible (10.0.20.x = VLAN 20), simple à écrire en règles ; adresses gaspillées | Économise des adresses ; lecture et règles plus complexes | Quelques machines, pas de pénurie d'adresses | Réseau avec des centaines de VLAN ou adresses comptées |
| C3 | Passerelle en .1 partout | Dernière adresse (.254) | Convention unique, facile à retenir ; aucun inconvénient notable | Habitude de certains réseaux ; aucun gain ici | Cohérence sur 6 zones | Si une convention imposée par un autre équipement l'exige |
| C4 | Fixes basses (.2 à .49), pool DHCP haut (.100 à .199) | Pool et fixes mélangés | Aucun conflit DHCP/fixe ; place gaspillée | Utilise tout le /24 ; risque de doublon | Zéro doublon exigé (règle « une adresse par service ») | Petit /24 presque plein |
| C5 | Réservation DHCP pour Kali (par adresse MAC), PC fixe en adresses fixes | Réservation aussi pour le PC fixe | Le PC fixe démarre sans le routeur et porte ses 3 adresses fixes ; une réservation (Kali) à gérer | Gestion centrale de toutes les machines ; incompatible avec les adresses supplémentaires de Samba et Jellyfin sur une interface en DHCP | Samba et Jellyfin exigent des adresses fixes sur le PC fixe (D4) | PC fixe sans services supplémentaires : réservation possible |
| C6 | Une adresse par service (alias sur le serveur) | Un port par service sur une seule adresse | Règles de pare-feu précises par service ; alias à maintenir | Configuration plus simple ; règles moins fines | Règle déjà écrite dans ce fichier et deny by default | Serveur à une seule interface et services nombreux : 1 adresse + ports |
| C7 | Pi-hole non fixé | Fixer une adresse maintenant | Ne contredit pas la décision 4 ; plan incomplet | Plan complet ; risque de réécrire | Décision 4 non tranchée | Après décision 4 |
| C8 | Samba et Jellyfin en VLAN 10, sur le PC fixe, adresses fixes | VLAN 20 | Accès restreint à l'admin ; moins pratique pour les postes | Pratique pour portable et téléphone ; zone moins protégée | Tranchée par D1 (VLAN 10) | Si les postes doivent accéder aux services au quotidien |
| C9 | Port VPN 51820/UDP | Autre port UDP | Port par défaut, documenté ; bien connu des scanners | Moins visible ; à retenir en plus | Aucun port fixé dans les sources | Réduire le bruit de scan sur le port d'entrée |

### Vérifications à faire avant configuration

1. **Relever l'adresse de la box** avec `ipconfig` (passerelle par défaut et masque), sur un poste branché sur le réseau familial.
2. **Appliquer la règle de bloc** (voir « Plage retenue ») : comparer l'adresse de la box au bloc 10.0.0.0/16 ; si elle est dans 10.0.0.0/8, changer de bloc comme prévu par la règle.
3. **Vérifier qu'aucune adresse n'est en double** : relire ce fichier (une adresse par ligne), puis contrôler les réservations DHCP et la table ARP après configuration.
4. Confirmer le point « à trancher » : emplacement de Pi-hole.
5. Reporter les plages validées dans `05-regles.md` (plan figé pour la maquette, à confronter à l'adresse réelle de la box).
