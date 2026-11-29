# Architecture

## Schéma

### Maquette Packet Tracer

![Maquette Packet Tracer de Sentinelle](../images/schema-packet-tracer.png)

Maquette Packet Tracer : elle montre la structure (frontière, zones, flux). Elle ne montre ni la configuration des VLAN ni les règles, qui sont dans les autres fichiers.

> La partie maison (box et zone familiale) n'est pas dans la maquette : elle est hors Sentinelle, volontairement. L'image ci-dessus montre l'ensemble. Le routeur 2911 représente le routeur Sentinelle, frontière de la zone.

## Flux principaux

| Flux | De | Vers | Passe par |
|---|---|---|---|
| Internet entrant (VPN) | Internet | Vestibule (VPN, 51820/UDP) | Box (redirection vers l'adresse WAN du routeur) → routeur Sentinelle (redirection vers 10.0.50.10) |
| Internet sortant | Zones | Internet | Routeur Sentinelle |
| Administration | Zone admin (10) | Routeur, serveur de services | Routeur Sentinelle |
| Invités | Salon (30) | Internet | Routeur Sentinelle |
| Maison | Réseau familial | Internet | Box (hors Sentinelle) |

> Seul flux entrant autorisé : le port VPN. La box redirige 51820/UDP vers l'adresse WAN du routeur Sentinelle ; le routeur redirige ensuite vers 10.0.50.10 (vestibule). Tout autre port reste fermé. Détail des règles dans `05-regles.md`.

## Zones

| Zone | VLAN | Rôle | Contenu |
|---|---|---|---|
| Admin | 10 | Administration | PC fixe, Kali, Samba, Jellyfin (sur le PC fixe) |
| Postes | 20 | Usage quotidien | PC portable, téléphone |
| Salon (invités gérés) | 30 | Invités, accès accordé par toi, surveillé | Appareils invités |
| Vestibule (DMZ) | 50 (figé) | Services exposés | VPN, honeypot |
| Chambre forte | 40 (figé) | Données et services critiques | SSO, Vaultwarden, Restic, Syslog, Grafana |
| Gestion | 99 | Administration des équipements | Routeur, switch, point d'accès |
| Maison (hors Sentinelle) | aucun | Réseau familial, non géré | Appareils de la famille |

## Équipements

| Équipement | Rôle | Retenu | État |
|---|---|---|---|
| Box internet | Liaison Internet, mode routeur (double NAT), bridge envisagé plus tard | ✅ | en place |
| Routeur Sentinelle | Pare-feu, frontière, VLAN | ✅ | à acheter |
| Switch manageable 8 ports | VLAN, trunk, SSH ; modèle à choisir (8 ports, VLAN, trunk, SSH) | ✅ | à acheter |
| Point d'accès TP-Link EAP225 | Wi-Fi : SSID postes (VLAN 20) et salon (VLAN 30), gestion en VLAN 99 | ✅ | à acheter |
| Hôte du VLAN 50 | VPN et honeypot ; à choisir (VM ou petit PC) | 🔁 | à trancher |
| PC fixe (16 Go) | Zone admin, VM, Samba et Jellyfin | ✅ | en place |
| Vieux PC (8 Go) | Rôle à définir | 🔁 | à trancher |

Miroir pour Suricata : à trancher (port de miroir SPAN à prévoir ; les 8 ports du switch sont déjà tous attribués).

### Zones et VLAN

> Schéma des VLAN à refaire (image supprimée car fausse) : il étiquetait le salon « fa0/5-7 » (le salon est sur Fa0/5 et 6), dessinait le point d'accès en VLAN 20 (il est en trunk 20, 30, 99), nommait le port du routeur « fa0/1 » (le routeur utilise Gi0/0) et n'avait pas la box. La référence est le plan de ports du switch (`04-adressage.md`, `configs/switch-2960-packet-tracer.txt`).

Zones VLAN (schéma à refaire). Le switch (2960) porte les VLAN 10, 20, 30, 40, 50 et 99. Le routeur 2911 est relié par sa Gi0/0 (trunk) au port Fa0/1 du switch. Le VLAN 50 et le VLAN 99 n'ont pas de machine en maquette ; le VLAN 40 a une machine prévue sur Fa0/8, pas encore branchée (sur le switch réel, le port 7 est prévu pour le VLAN 50). Exemples dans `configs/` ; les fichiers Cisco sont appliqués en maquette (voir `06-tests.md`) ; rien sur matériel réel.

> Le schéma ne représente que la partie "Sentinelle". Le routeur 2911 représente le routeur Sentinelle, frontière de la zone.
