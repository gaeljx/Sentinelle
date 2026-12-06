# Exemples de configuration

Exemple pédagogique, pas encore testé sur matériel réel.

Ces fichiers servent à **comprendre** le plan Sentinelle et à le **rejouer en lab** (Packet Tracer pour la maquette). Ce sont des exemples : ils ne sont pas la configuration en production.

## Contenu

| Fichier | Équipement | Usage |
|---|---|---|
| `switch-2960-packet-tracer.txt` | Switch Cisco 2960 (maquette) | VLAN, trunks, ports access, gestion en VLAN 99 |
| `routeur-2911-packet-tracer.txt` | Routeur Cisco 2911 (maquette) | Sous-interfaces 802.1Q, DHCP, liste d'accès deny by default à maison, NAT |
| `routeur-mikrotik-routeros.rsc` | MikroTik hEX RB750Gr3 (matériel réel) | Équivalent RouterOS : VLAN, DHCP, pare-feu, NAT, entrée VPN |
| `point-acces-tl-ea225.md` | Point d'accès TP-Link EAP225 | Multi-SSID vers VLAN 20 et 30, gestion en VLAN 99 |

## À savoir avant de les lire

- **Adresses** : celles du plan validé de [`../docs/04-adressage.md`](../docs/04-adressage.md), bloc **10.0.0.0/16**, un /24 par VLAN (10.0.<VLAN>.0/24), passerelle en .1. Elles seront à reporter après relevé de la box ; l'adresse WAN n'est pas dans ces fichiers.
- **Règles** : les listes d'accès traduisent [`../docs/05-regles.md`](../docs/05-regles.md) (deny by default à maison, deny by default). Les lignes marquées « à trancher » dans ce document sont ici des **choix d'exemple**, signalés en commentaire.
- **Valeurs d'exemple** : toutes les valeurs précises (adresses, ports, noms, durées) sont choisies arbitrairement, voir [`../README.md`](../README.md#valeurs-dexemple-choisies-arbitrairement).
- **Secrets** : tout mot de passe, clé ou phrase secrète est un **espace réservé** (`CHANGE-ME`). Aucune valeur réelle n'est publiée. Ne jamais remplacer `CHANGE-ME` dans un fichier du dépôt : le faire sur l'équipement.
- **Testé en maquette seulement : voir [`../docs/06-tests.md`](../docs/06-tests.md) (T4, T5, T7 et T6 pour le SSH réussis ; T2, T3, T8, T9 en cours) ; rien sur matériel réel.** Les autres critères restent « pas touché » tant qu'une sortie réelle n'est pas consignée.
- **Ordre d'application** : voir [`../docs/10-checklist-jour-j.md`](../docs/10-checklist-jour-j.md) (switch, puis routeur, puis point d'accès).
- **Lab isolé** : tout test d'attaque se fait uniquement dans un lab appartenant à l'utilisateur.
