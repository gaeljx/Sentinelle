# Architecture

## Schéma

### Maquette Packet Tracer

![Maquette Packet Tracer de Sentinelle](../images/schema-packet-tracer.png)

Maquette Packet Tracer : elle montre la structure (frontière, zones, flux). Elle ne montre ni la configuration des VLAN ni les règles, qui sont dans les autres fichiers.

> Le HomeRouter représente la box réelle (routeur Wi-Fi). Le routeur 2911 représente le routeur Sentinelle, frontière de la zone.

## Flux principaux

| Flux | De | Vers | Passe par |
|---|---|---|---|
| Internet entrant (VPN) | Internet | Vestibule (VPN, port redirigé par la box) | Box (redirection) → routeur Sentinelle |
| Internet sortant | Zones | Internet | Routeur Sentinelle |
| Administration | Zone admin (10) | Routeur, serveur de services | Routeur Sentinelle |
| Invités | Salon (30) | Internet | Routeur Sentinelle |
| Maison | Réseau familial | Internet | Box (hors Sentinelle) |

> Seul flux entrant autorisé : le port VPN, redirigé par la box vers le vestibule. Tout autre port reste fermé. Détail des règles dans `05-regles.md`.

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
| Switch manageable 8 ports | VLAN, trunk | ✅ | à acheter |
| PC fixe (16 Go) | Zone admin, VM, Samba et Jellyfin | ✅ | en place |
| Vieux PC (8 Go) | Rôle à définir | 🔁 | à trancher |

Miroir pour Suricata : à trancher (port de miroir SPAN à prévoir ; les 8 ports du switch sont déjà tous attribués).

### Zones et VLAN

![Schéma Packet Tracer avec VLAN (zones 10, 20, 30, 40, 50, 99)](../images/schema_vlans.png)

Schéma Packet Tracer des zones VLAN. Le switch (2960) porte les VLAN 10, 20, 30, 40, 50 et 99. Le routeur 2911 est relié en fa0/1 (trunk). Le VLAN 99 et le VLAN 50 n'ont pas de machine en maquette (sur le switch réel, le port 7 est prévu pour le VLAN 50). Des exemples de configuration sont dans `configs\`, non testés.

> Le schéma ne représente que la partie "Sentinelle". Le routeur 2911 représente le routeur Sentinelle, frontière de la zone.
