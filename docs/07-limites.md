# 07 - Limites connues

Statut : **conception, rien n'est configuré ni testé**. Ce fichier liste ce qui limite le projet ou ses tests aujourd'hui.

Liens : [Règles](05-regles.md) · [Tests](06-tests.md) · [Décisions](03-decisions.md) · [Adressage](04-adressage.md)

| # | Limite | Conséquence | Critères ou fichiers touchés | Suite prévue |
|---|---|---|---|---|
| L1 | **Double NAT** : la box reste en mode routeur (décision 1) | Deux niveaux de NAT ; le port VPN doit être redirigé par la box vers le vestibule ; vérification de l'entrée unique plus délicate | S1, S10 | Passage en bridge envisagé plus tard : Sentinelle deviendrait routeur de bordure. Date : à trancher |
| L2 | **Wi-Fi VLAN non testé en maquette** | Le multi-SSID vers VLAN (postes, salon) ne peut pas être validé en Packet Tracer | S3, S4, S6 | Test sur matériel réel une fois le point d'accès reçu (Wi-Fi d'abord, puis VLAN) |
| L3 | **Sniffer non branché** | Pas de capture réelle sur le réseau ; vérification du chiffrement limitée au lab | S12, S17 | Branchement plus tard, pour les tests |
| L4 | **Vieux PC non tranché** : système non fixé (voir `01-contexte.md`), Windows ou Linux (`09-supervision.md` suppose Linux) ; nombre de ports Ethernet et RAM (8 Go) à relever | Rôle de serveur de services non confirmé ; mini PC (2 ports, 16 Go) en option | S7, S14, S18 ; décision 7 | Relever ports et RAM, puis choisir vieux PC ou mini PC ; aligner les deux documents |
| L5 | **Pi-hole non placé** | Le DNS par zone n'est pas défini ; aucune règle DNS écrite | `05-regles.md` | Décision 4 : probablement le serveur de services, à confirmer |
| L6 | **Adressage figé, non confronté à la box** | Plan figé pour la maquette, à confronter à l'adresse réelle de la box ; ports de plusieurs règles encore à compléter | `04-adressage.md`, `05-regles.md`, S3 à S10 | Relever l'adresse de la box, vérifier l'absence de chevauchement avec 10.0.0.0/16 |
| L7 | **Packet Tracer ne remplace pas le matériel réel** | La maquette (routeur 2911, switch 2960, box simulée par un HomeRouter) valide la logique des VLAN, pas les fonctions de RouterOS, Suricata, WireGuard, Cowrie, Restic ni les performances | Tous | Maquette d'abord, puis matériel, puis remplacer « non testé » par des sorties réelles |
| L8 | **VLAN 50 et 99 sans machine en maquette** | Les règles d'isolation du vestibule et de la gestion ne sont pas vérifiables en maquette. Le VLAN 50 a maintenant un port physique prévu (port 7 du switch réel) ; le VLAN 99 passe par le trunk du point d'accès | S5, S6 | Ajouter une machine par VLAN dans la maquette ; brancher la machine du vestibule sur le port 7 |

## Autres points ouverts

- Services ouverts aux invités (salon) : à trancher.
- Samba et Jellyfin : sur le PC fixe, zone admin (VLAN 10), adresses fixes, décisions D1 et D4.
- Nom du VLAN 40 (« Chambre forte » ou « Services ») et contenu définitif du VLAN 50 (VPN, honeypot) : à trancher.
- Disque dédié à la sauvegarde : à choisir (S19, S20).
- Supervision limitée au PC fixe et au serveur de services : le reste est hors périmètre, par choix.
- Appareils de la famille et réseau familial : hors périmètre, non gérés.

## Rappel

Aucun élément du projet n'est configuré ni testé à ce jour. Tout test d'intrusion reste limité à un lab isolé appartenant à l'utilisateur.
