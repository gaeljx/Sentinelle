# Sentinelle

Lab réseau et sécurité domestique : protéger une zone de mon réseau, contrôler ce qui y entre et en sort, détecter les intrusions.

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
| Choix d'exemple des règles 7, 8, 11, 16, 17 et 18 | signalés « choix d'exemple » dans les configs | `configs/`, `docs/05-regles.md` |

> Schéma des VLAN à refaire (image supprimée car fausse) : il étiquetait le salon « fa0/5-7 » (le salon est sur Fa0/5 et 6), dessinait le point d'accès en VLAN 20 (il est en trunk 20, 30, 99), nommait le port du routeur « fa0/1 » (le routeur utilise Gi0/0) et n'avait pas la box. La référence est le plan de ports du switch (`04-adressage.md`, `configs/switch-2960-packet-tracer.txt`).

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
- [ ] Plan d'adressage (`04-adressage.md`) : en cours (figé ; tests en maquette en cours, voir `docs/06-tests.md`)
- [ ] Règles pare-feu (`05-regles.md`) : en cours
- [x] Maquette Packet Tracer : faite (partielle)
- [ ] Tests et preuves (`06-tests.md`) : en cours : maquette Packet Tracer (S2, S3, S6, S7, S8, S9 partiels ; natif 999 validé sur Fa0/1) ; matériel réel non fait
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
