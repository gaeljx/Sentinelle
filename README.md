# Sentinelle

Lab réseau et sécurité domestique : protéger une zone de mon réseau, contrôler ce qui y entre et en sort, détecter les intrusions.

## Comment lire ce dépôt

### Ordre de lecture

1. **Ce README** : le projet, son état et les statuts.
2. [00-conception](docs/00-conception.md) puis [01-contexte](docs/01-contexte.md) : pourquoi le projet, et ce qu'il doit protéger.
3. [02-architecture](docs/02-architecture.md) : les zones (VLAN) et les équipements.
4. [03-décisions](docs/03-decisions.md) : les choix retenus et leurs raisons.
5. [04-adressage](docs/04-adressage.md) : le plan des adresses.
6. [05-règles](docs/05-regles.md) : ce que le pare-feu autorise et refuse.
7. [06-tests](docs/06-tests.md) : ce qui est prouvé, avec les sorties réelles.
8. [07-limites](docs/07-limites.md) : ce qui n'est pas couvert, et les points à vérifier.
9. [08-retour](docs/08-retour.md) et [09-supervision](docs/09-supervision.md).
10. [10-checklist](docs/10-checklist-jour-j.md) : la procédure de branchement réel.

Dossiers : `configs/` (configurations d'exemple), `maquette/` (fichier Packet Tracer), `captures/` (preuves des tests et schéma de la maquette).

### Statuts

Quatre statuts seulement, partout dans le projet :

| Statut | Sens |
|---|---|
| **pas touché** | rien n'est fait ou testé |
| **en cours** | commencé, pas terminé (un test est « en cours » tant qu'une partie seulement est prouvée) |
| **validé** | fait ; pour un test, prouvé par une sortie réelle |
| **à trancher** | une décision est attendue de ta part |

### Numérotations

Quatre familles seulement :

| Préfixe | Ce que c'est | Où le trouver |
|---|---|---|
| T1 à T22 | critères de test (ce qu'on veut prouver) | [06-tests](docs/06-tests.md) |
| R1 à R22 | lignes du tableau du pare-feu | [05-règles](docs/05-regles.md), section 3 |
| D1 à D11 | décisions retenues, avec leur raison (D8.1 à D8.4 : plan d'adressage) | [03-décisions](docs/03-decisions.md) |
| L1 à L19 | limites connues (L1 à L9) et points à vérifier sur Packet Tracer (L10 à L19) | [07-limites](docs/07-limites.md) |

Sans numéro : les principes du pare-feu (section 1 de [05-règles](docs/05-regles.md)) et les choix comparés (fin de [04-adressage](docs/04-adressage.md)).

## En bref
- **Problème** : un réseau domestique est plat, tout le monde se voit, rien n'est contrôlé.
- **Solution** : une zone protégée, séparée par VLAN, derrière un routeur-pare-feu, avec chiffrement et détection.
- **Ce que ça démontre** : segmentation, pare-feu, chiffrement, supervision, méthode documentée.

## Architecture
Internet → Box (mode routeur, double NAT ; bridge envisagé plus tard) → Routeur Sentinelle (pare-feu, frontière) → Switch manageable → Zones (VLAN)

| Zone | VLAN | Contenu |
|---|---|---|
| Admin | 10 | PC fixe principal |
| Postes | 20 | PC portable, téléphone |
| Salon (invités gérés) | 30 | Invités, accès accordé au cas par cas |
| Chambre forte | 40 | Mots de passe, sauvegardes, journaux, supervision |
| Vestibule (DMZ) | 50 | VPN (seule entrée depuis Internet), leurre honeypot |
| Gestion | 99 | Routeur, switch, point d'accès |
| Hors Sentinelle | aucun | Appareils de la famille, non gérés |

## Valeurs d'exemple (choisies arbitrairement)

Toutes les valeurs sensibles ou précises de ce projet ont été choisies au hasard ou par convention, pour ne publier aucune vraie information du réseau personnel.

| Élément | Valeur d'exemple | Où elle apparaît |
|---|---|---|
| Plage d'adresses | 10.0.0.0/16, un /24 par VLAN | `docs/04-adressage.md`, `configs/` |
| Passerelles, routeur, switch, point d'accès | .1, .2, .3 de chaque plage (ex. 10.0.99.1, .2, .3) | `docs/04-adressage.md`, `configs/` |
| Machines et services | PC fixe, Kali, Samba, Jellyfin, VPN, honeypot, chambre forte (adresses fixes du plan) | `docs/04-adressage.md`, `docs/05-regles.md` |
| Ports | 51820/UDP (VPN), 2222 (honeypot), 9100 (exporter), 443, 8000, 514, 3000, 9090, 8096, 445 | `docs/04-adressage.md`, `configs/` |
| Noms | VLAN, ACL, SSID (SENTINELLE-POSTES, SENTINELLE-SALON), domaine, pools DHCP | `configs/` |
| Mots de passe et secrets | tous `CHANGE-ME`, à remplacer avant tout usage réel | `configs/` |
| Adresses MAC | placeholders `<MAC-...>`, à saisir sur les équipements | `configs/` |
| Serveur DNS | celui de la box, à relever ; DNS des zones à trancher (Pi-hole) | `configs/`, `docs/05-regles.md` |
| Baux DHCP et plages dynamiques | valeurs de convention | `configs/`, `docs/04-adressage.md` |
| Choix d'exemple des R7, R8, R11, R16, R17 et R18 | signalés « choix d'exemple » dans les configs | `configs/`, `docs/05-regles.md` |


Schéma détaillé et analogie maison : [docs/02-architecture.md](docs/02-architecture.md) et [docs/00-conception.md](docs/00-conception.md)

## Objectifs
Confidentialité, contrôle des accès, identification, filtrage entrant et sortant, intégrité, disponibilité, récupération, détection.
Détail et critères de validation : [docs/01-contexte.md](docs/01-contexte.md), [docs/06-tests.md](docs/06-tests.md)

## Décisions clés
Les choix retenus et leurs raisons : [docs/03-decisions.md](docs/03-decisions.md)

## Avancement
- [x] Périmètre et objectifs définis
- [x] Analogie maison et tableau de conception
- [ ] Schéma réseau validé
- [ ] Plan d'adressage (`04-adressage.md`) : validé pour la maquette ; à confronter à l'adresse réelle de la box (voir `docs/06-tests.md`)
- [ ] Règles pare-feu (`05-regles.md`) : en cours
- [ ] Maquette Packet Tracer : en cours
- [ ] Tests et preuves (`docs/06-tests.md`) : maquette Packet Tracer : T4, T5, T7 et T6 (SSH seulement) réussis ; T2, T3, T8 et T9 en cours (Internet et journalisation restent à tester sur matériel) ; T1 et T10 à T22 non faits ; matériel réel non fait.
- [ ] Détection (Suricata, logs)

## Limites connues
Voir [docs/07-limites.md](docs/07-limites.md) : ce qui n'est pas couvert et pourquoi.

## Matériel
- PC fixe (Windows 11, 16 Go RAM), PC portable, téléphone
- Vieux PC (8 Go), rôle à définir
- Routeur (MikroTik hEX prévu dans les exemples) : à acheter
- Switch manageable : modèle à choisir (8 ports, VLAN, trunk, SSH)
- Point d'accès TP-Link EAP225 (Wi-Fi, SSID vers VLAN 20 et 30)
- Hôte du VLAN 50 (VPN, honeypot) : à choisir (VM ou petit PC)

## Documentation
[Contexte](docs/01-contexte.md) · [Conception](docs/00-conception.md) · [Architecture](docs/02-architecture.md) · [Décisions](docs/03-decisions.md) · [Adressage](docs/04-adressage.md) · [Règles](docs/05-regles.md) · [Tests](docs/06-tests.md) · [Limites](docs/07-limites.md) · [Retour](docs/08-retour.md) · [Supervision](docs/09-supervision.md) · [Checklist du jour J](docs/10-checklist-jour-j.md)
