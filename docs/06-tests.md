# 06 - Tests et critères de validation

Statut : **Tests exécutés en maquette : T2 (en cours : refus validé, journalisation non testable en maquette), T3 (en cours : refus validé, « Internet répond » non testable), T4, T5 et T7 (réussis), T6 (réussi pour le SSH seulement ; Winbox et web hors maquette) (sorties et captures ci-dessous), T8 (en cours : serveur de services absent), T9 (en cours : natif 999 validé sur Fa0/1, Fa0/4 non testé faute de point d'accès). Les autres : pas touché. Rien sur matériel réel.** Un test ne change de statut qu'avec une sortie réelle et une capture dans ce dépôt.

Liens : [Règles](05-regles.md) · [Adressage](04-adressage.md) · [Limites](07-limites.md)

> **Règle absolue** : toute attaque ou test d'intrusion se fait dans un lab isolé (Packet Tracer, GNS3, VM) appartenant à l'utilisateur. Jamais sur la box de production, le réseau familial, un voisin, l'université ou Internet. Sur le réseau réel, seulement des vérifications passives de ses propres équipements.

Les commandes sont **indicatives** : RouterOS est prévu sur le matériel réel, routeur 2911 et switch 2960 en maquette Packet Tracer. Les critères T1 à T22 sont à valider par l'utilisateur (conserver, modifier, supprimer).

## Captures de mise en place

Captures : [routeur-interfaces](../captures/mise-en-place-routeur-interfaces.png) (`show ip interface brief`) · [routeur-acl-v30-config](../captures/mise-en-place-routeur-acl-v30-avant-test.png) (`show access-lists ACL-V30-IN`, avant test) · [PC-invite-dhcp](../captures/mise-en-place-pc-invite-dhcp.png) (PC invité, adresse DHCP du VLAN 30).

Interfaces du routeur (capture `mise-en-place-routeur-interfaces.png`), commande tapée :

```
show ip interface brief
```

Sortie :

```
Interface                  IP-Address      OK? Method Status                Protocol
GigabitEthernet0/0         unassigned      YES unset  up                    up
GigabitEthernet0/0.10      10.0.10.1       YES manual up                    up
GigabitEthernet0/0.20      10.0.20.1       YES manual up                    up
GigabitEthernet0/0.30      10.0.30.1       YES manual up                    up
GigabitEthernet0/0.40      10.0.40.1       YES manual up                    up
GigabitEthernet0/0.50      10.0.50.1       YES manual up                    up
GigabitEthernet0/0.99      10.0.99.1       YES manual up                    up
GigabitEthernet0/1         unassigned      YES DHCP   down                  down
GigabitEthernet0/2         unassigned      YES unset  administratively down down
Vlan1                      unassigned      YES unset  administratively down down
```

Binding DHCP : [routeur-dhcp-binding](../captures/mise-en-place-routeur-dhcp-binding.png)

Commande tapée sur le routeur :

```
show ip dhcp binding
```

Sortie :

```
IP address       Client-ID/              Lease expiration        Type
                 Hardware address
10.0.30.100      0090.2138.000D          --                      Automatic
```

## 1. Un test par objectif de sécurité

| Objectif | Critères liés | Test | Méthode | Résultat attendu | Résultat |
|---|---|---|---|---|---|
| 1. Confidentialité | T12 | Capture d'un échange sensible dans le lab isolé | Wireshark sur le lab : filtrer l'échange VPN, SSH, HTTPS | Aucun contenu lisible ; pas de Telnet ni de HTTP en clair pour l'administration | pas touché |
| 2. Accès | T3, T4, T5, T6, T7, T10 | Tentatives de connexion entre zones | Depuis chaque zone : ping et connexion vers les autres (voir T3 à T10) | Seuls les flux prévus dans `05-regles.md` passent | en cours (T4, T5, T6, T7 réussis ; T3 : Internet non testable en maquette ; voir sorties réelles) |
| 3. Identité | T11 | Connexion sans second facteur ou sans clé | Tentative sur un service de la chambre forte dans le lab | Refus sans 2FA ou sans clé SSH sur les services de la chambre forte (routeur et switch : mot de passe seul accepté en exemple) | pas touché |
| 4. Entrées et sorties | T1, T2, T3 | Lecture des redirections de la box et des règles | Config de la box et du routeur ; refus volontaire dans le lab | Une seule entrée (port VPN) ; dernière règle de refus journalisée | en cours (T2 et T3 : refus validés, journalisation non testable en maquette ; T1 pas touché) |
| 5. Intégrité | T13 | Modification volontaire d'un fichier ou d'une config | Dans le lab isolé : modifier, puis relever l'alerte ou la différence | Modification détectée | pas touché |
| 6. Disponibilité | T18 | Lecture de l'état des services | Tableau Grafana, état des services en haut | Services annoncés joignables | pas touché |
| 7. Récupération | T19, T20 | Restauration d'un échantillon | `restic snapshots`, restauration dans un dossier de test, comparaison de hash | Fichier restauré identique à l'original | pas touché |
| 8. Détection | T17, T15, T16 | Intrusion de test dans le lab isolé | Connexion de test vers le honeypot (Cowrie) ; surveillance Suricata | Alerte générée et reçue | pas touché |

## 2. Critères T1 à T22

### Entrées et sorties

| # | Critère | Vérification pressentie | Commande ou méthode | Résultat attendu | Résultat |
|---|---|---|---|---|---|
| T1 | Une seule entrée depuis Internet : le port VPN (WireGuard). La box redirige 51820/UDP vers l'adresse WAN du routeur ; le routeur redirige vers 10.0.50.10 | Lecture des redirections de la box ; vérification depuis une source extérieure, sur sa propre IP seulement ; lecture de la redirection du routeur | Page de redirections de la box (lecture) ; sur le routeur : `show ip nat translations` (2911) ou `/ip firewall nat print` (RouterOS) ; test depuis l'extérieur vers sa propre IP seulement, jamais vers une IP tierce | Une seule redirection sur la box ; une seule traduction statique 51820/UDP vers 10.0.50.10 sur le routeur ; aucun autre port ouvert | pas touché (maquette : redirection NAT non posée, commentée dans la config ; T1 testable seulement sur matériel) |
| T2 | Deny by default : tout flux non autorisé est bloqué et journalisé | Dernière règle de refus avec journalisation | Lecture de la config du pare-feu ; refus volontaire depuis une zone du lab, puis lecture des logs | Règle de refus finale présente ; le refus apparaît dans les logs | en cours (journalisation non disponible en maquette, L13 ; voir sortie réelle ci-dessous) |
| T3 | Le salon (VLAN 30) n'accède qu'à Internet | Test depuis un PC invité | Ping et connexion vers VLAN 10, 20, 40, 50, 99 et vers le réseau de la maison (réseaux privés de la box) ; accès Internet | Internet répond ; les autres échouent (sauf exception documentée) | en cours (refus vers 10.0.10.1, 10.0.20.1, 10.0.40.1, 10.0.50.1 et 10.0.99.1 vérifié après natif 999 le 2026-11-29 ; réseau de la maison (192.168.0.0/16) refusé, compteur propre de 4 matches (test du 2026-11-29) ; « Internet répond » non testable en maquette : pas de box ni de serveur extérieur ; voir sorties réelles ci-dessous) |
| T4 | Les postes (VLAN 20) n'atteignent que les services utiles ; la liste est vide par défaut (R9, à trancher) | Test depuis le portable | Ping et connexion vers VLAN 10, 40, 99 ; connexion aux services listés (aucun tant que la liste est vide) | Aucun service joignable tant que la liste n'est pas remplie, sauf DNS vers le routeur (port 53) ; VLAN 10, 40, 99 refusés | réussi (refus vers 10.0.10.1, 10.0.30.1, 10.0.40.1, 10.0.50.1, 10.0.99.1 ; compteur propre à 20 ; captures T4) |

### Isolation et accès

| # | Critère | Vérification pressentie | Commande ou méthode | Résultat attendu | Résultat |
|---|---|---|---|---|---|
| T5 | Le vestibule (VLAN 50) n'a aucun accès vers les zones internes | Depuis le honeypot ou l'hôte VPN (port 7 du switch) | Ping et connexion vers VLAN 10, 20, 30, 40, 99 ; lecture des compteurs de refus | Tout échoue ; compteur de refus qui augmente | réussi (refus vers 10.0.10.1, 10.0.20.1, 10.0.30.1, 10.0.40.1, 10.0.99.1 ; compteur propre à 20 ; captures T5) |
| T6 | Le VLAN 99 n'est jamais accessible depuis le Wi-Fi, le salon ou les postes | Depuis VLAN 20 et 30, puis depuis VLAN 10 | SSH, Winbox et web vers le routeur et le switch | Échec depuis 20 et 30 ; réussite depuis VLAN 10 seulement | réussi pour SSH (switch et routeur ; PC_ADMIN connecté, PC2 et PC_SALON refusés ; pings validés ; Winbox et web hors maquette : MikroTik et `no ip http server`) ; captures T6 |
| T7 | Chambre forte (VLAN 40) accessible depuis l'admin uniquement | Depuis VLAN 10, puis 20, 30, 50 | Connexion aux services de la chambre forte | Joignable depuis 10 ; refus depuis 20, 30, 50 | réussi (admin vers 10.0.40.30 réussi ; refus depuis 40 vers 10.0.10.1, depuis 20, 30 et 50 ; captures T7) |
| T8 | Admin (VLAN 10) atteint le routeur et le serveur de services | Depuis le PC fixe | Ping et connexion de service | Réussite | en cours (routeur joignable depuis 10 : `ping 10.0.10.1` réussi ; gestion joignable depuis 10 : `ping 10.0.99.1` et `10.0.99.2` réussis ; serveur de services absent de la maquette) |
| T9 | Le trunk et les ports du switch suivent le plan de branchement | Lecture de la config du switch (maquette) | `show vlan brief`, `show interfaces trunk` | Port 1 trunk (tous les VLAN) ; port 2 access VLAN 10, 2 adresses MAC maximum ; port 3 access VLAN 20 ; port 4 trunk (VLAN 20, 30 et 99) ; ports 5 et 6 access VLAN 30 ; port 7 access VLAN 50 (2 adresses MAC maximum) ; port 8 access VLAN 40 ; côté point d'accès : VLAN 99 en trunk, gestion 10.0.99.3 ; ports libres de la maquette désactivés (le switch réel de 8 ports n'en a pas) ; natif 999 sur Fa0/1 et Fa0/4 | en cours (maquette, natif 999 : VLAN et trunk Fa0/1 vérifiés le 2026-11-29 ; port-security et ports 9-24 vérifiés le 2026-11-29 ; Fa0/4 non validé, AP absent) |
| T10 | La maison (hors VLAN) n'a aucune route vers les VLAN Sentinelle | Depuis le réseau familial, dans le lab si possible | Tentative de joindre chaque zone | Aucune zone joignable ; seul le port VPN est visible | pas touché |

### Identité, confidentialité et intégrité

| # | Critère | Vérification pressentie | Commande ou méthode | Résultat attendu | Résultat |
|---|---|---|---|---|---|
| T11 | Accès vérifié : mot de passe seul accepté en exemple pour le routeur et le switch ; 2FA (SSO) et clé SSH à mettre en place sur les services de la chambre forte | Connexion sans second facteur ou sans clé | Tentative sur un service de la chambre forte (lab) | Connexion refusée sur les services de la chambre forte ; routeur et switch : accès par mot de passe (exemple) | pas touché |
| T12 | Le trafic sensible est chiffré (VPN, SSH, HTTPS) | Capture dans le lab isolé | Wireshark ; recherche de Telnet et HTTP en clair | Aucun contenu lisible ; pas de Telnet ni HTTP en clair pour l'administration | pas touché |
| T13 | Une modification de fichier ou de config est détectée | Modification volontaire dans le lab isolé | Modifier un fichier ou une config, puis lire l'alerte ou la différence | Alerte ou différence visible | pas touché |

### Supervision et détection

| # | Critère | Vérification pressentie | Commande ou méthode | Résultat attendu | Résultat |
|---|---|---|---|---|---|
| T14 | Supervision limitée au PC fixe (windows_exporter configuré sur 9100) et au serveur de services (Node Exporter), port 9100 | Cibles Prometheus | Page des cibles Prometheus ; test du port 9100 depuis les autres zones | Deux cibles « up » seulement ; 9100 non joignable depuis les zones 20, 30, 50 et 99 (la zone 10 est exclue : chambre forte, l'admin atteint la chambre forte) | pas touché |
| T15 | Les alertes arrivent sur le téléphone via ntfy. Condition : ntfy doit être joignable depuis le VLAN 20 (règle à trancher) | Arrêt volontaire d'un service dans le lab | Arrêter un service, attendre l'alerte | Notification reçue | pas touché |
| T16 | Les logs du routeur et du pare-feu (refus inclus) arrivent sur Syslog (VLAN 40) | Refus volontaire | Provoquer un refus, puis lire Syslog ou Grafana | Le refus apparaît | pas touché |
| T17 | Une intrusion de test génère une alerte (Suricata, honeypot Cowrie) | Connexion de test dans le lab isolé | Connexion vers le honeypot depuis le lab | Alerte reçue | pas touché |
| T18 | Disponibilité : les services annoncés sont joignables | Tableau de bord | État des services en haut du tableau Grafana | Services annoncés à l'état joignable | pas touché |

### Sauvegarde

| # | Critère | Vérification pressentie | Commande ou méthode | Résultat attendu | Résultat |
|---|---|---|---|---|---|
| T19 | Sauvegarde Restic planifiée vers le disque dédié | Statut de la dernière sauvegarde | Grafana ; `restic snapshots` | Instantanés listés ; statut visible | pas touché |
| T20 | Restauration vérifiée : un fichier restauré est identique à l'original | Restauration d'un échantillon | Restauration dans un dossier de test, puis comparaison de hash | Hash identiques | pas touché |

### Documentation

| # | Critère | Vérification pressentie | Commande ou méthode | Résultat attendu | Résultat |
|---|---|---|---|---|---|
| T21 | Plan d'adressage, règles de pare-feu et tests écrits, à jour | Présence des fichiers dans le dépôt | Lecture de `04-adressage.md`, `05-regles.md`, `06-tests.md` | Trois fichiers présents ; adressage validé, voir `04-adressage.md` | pas touché |
| T22 | Aucun secret réel dans le dépôt ou le vault | Relecture avant publication | Relecture manuelle avant chaque publication | Aucun mot de passe, clé ou IP privée réelle | pas touché |

### Sortie réelle : T2 (historique, natif 1, avant D10)

Statut : **en cours**. Le refus fonctionne ; la journalisation n'est pas disponible en maquette (L13) et reste à tester sur matériel.

Deux séries de pings refusés ont été faites depuis le PC invité (VLAN 30, DHCP 10.0.30.100) : `ping 10.0.10.10` (première série) et `ping 10.0.10.1` (série capturée, `T2-pc-invite-ping-refuse-vlan10.png`). Compteur remis à zéro après la première série (10.0.10.10), avant la série 10.0.10.1 : le compteur à 4 matches correspond à cette série, capturée (T2-pc-invite-ping-refuse-vlan10.png et T2-routeur-acl-v30-compteur-4.png).

Première série, commande tapée :

```
ping 10.0.10.10
```

Sortie :

```
Reply from 10.0.30.1: Destination host unreachable.
Reply from 10.0.30.1: Destination host unreachable.
Reply from 10.0.30.1: Destination host unreachable.
Reply from 10.0.30.1: Destination host unreachable.

Packets: Sent = 4, Received = 0, Lost = 4 (100% loss)
```

Série capturée, commande tapée sur le PC invité :

```
ping 10.0.10.1
```

Sortie (même résultat, voir `T2-pc-invite-ping-refuse-vlan10.png`) :

```
Reply from 10.0.30.1: Destination host unreachable.
Reply from 10.0.30.1: Destination host unreachable.
Reply from 10.0.30.1: Destination host unreachable.
Reply from 10.0.30.1: Destination host unreachable.

Packets: Sent = 4, Received = 0, Lost = 4 (100% loss)
```

Commande tapée, sur le routeur :

```
show access-lists ACL-V30-IN
```

Sortie (extrait : permit DHCP, deny vers le bloc interne, permit Internet, deny final) :

```
permit udp any eq bootpc any eq bootps (2 match(es))
deny ip 10.0.30.0 0.0.0.255 10.0.0.0 0.0.255.255 (4 match(es))
permit ip 10.0.30.0 0.0.0.255 any
deny ip any any
```

Captures : [T2-ping-refuse](../captures/T2-pc-invite-ping-refuse-vlan10.png) · [T2-access-lists](../captures/T2-routeur-acl-v30-compteur-4.png)

Conclusion : la règle de refus vers le bloc interne compte les 4 pings ; le refus final est présent ; la journalisation est non vérifiable en maquette (L13). Le statut reste « en cours » tant que la journalisation n'est pas testée sur matériel.

### Sortie réelle : T3 (historique, natif 1, avant D10)

Statut : **en cours**. Les réseaux internes sont refusés ; le point « Internet répond » n'est pas testable en maquette (pas de box ni de serveur côté extérieur).

Commandes tapées sur le PC invité (10.0.30.100, DHCP), chacune avec la même sortie :

```
ping 10.0.20.1
ping 10.0.40.1
ping 10.0.50.1
```

Sortie de chacun :

```
Reply from 10.0.30.1: Destination host unreachable.
Reply from 10.0.30.1: Destination host unreachable.
Reply from 10.0.30.1: Destination host unreachable.
Reply from 10.0.30.1: Destination host unreachable.

Packets: Sent = 4, Received = 0, Lost = 4 (100% loss)
```

Commandes tapées sur le routeur, après `clear access-list counters ACL-V30-IN` :

```
show access-lists ACL-V30-IN
```

Sortie (extrait) :

```
deny ip 10.0.30.0 0.0.0.255 10.0.0.0 0.0.255.255 (12 match(es))
permit ip 10.0.30.0 0.0.0.255 any
deny ip any any
```

Captures : [T3-ping-refuse](../captures/T3-pc-invite-ping-refuse-vlan20-40-50.png) · [T3-access-lists](../captures/T3-routeur-acl-v30-compteur-12.png)

Conclusion : les trois réseaux internes sont refusés ; le compteur compte 12 = 3 pings × 4 paquets ; la vérification « Internet répond » est à faire sur matériel avec une box ; statut T3 en cours.

### Captures : T9 (switch SW1, maquette, natif 1, avant la D10)

Captures : [T9-switch-vlan-brief](../captures/T9-switch-vlan-brief.png) (`show vlan brief`) · [T9-switch-fa0-4](../captures/T9-switch-fa0-4.png) (`show interfaces FastEthernet0/4 switchport`).

Trunk : **historique**, pris avec le natif 1 (avant la D10). Le natif 999 est validé sur Fa0/1 depuis le 2026-11-29 (voir « Sorties réelles après natif 999 »). Fa0/4 : configuration vérifiée (mode trunk administratif, VLAN 20, 30, 99 autorisés, capture [T9-switch-fa0-4](../captures/T9-switch-fa0-4.png)), mais trunk opérationnel pas touché (« Operational Mode: down ») tant que l'AP n'est pas branché ; non validé.

Note : les captures vlan-brief et fa0-4 ci-dessus datent du natif 1. Elles sont conservées comme historique ; les preuves du natif 999 sont dans la section « Sorties réelles après natif 999 ».

Recollage natif 999 : **fait le 2026-11-29**, voir la section « Sorties réelles après natif 999 ». Reste à faire : Fa0/4 avec l'AP. Le ping du switch vers le routeur est bloqué par l'ACL du VLAN 99, c'est voulu (le test se fait depuis le PC admin).

Commande tapée sur le switch (natif 1, avant la D10) :

```
show interfaces trunk
```

Sortie :

```
Port        Mode         Encapsulation  Status        Native vlan
Fa0/1       on           802.1q         trunking      1

Port        Vlans allowed on trunk
Fa0/1       10,20,30,40,50,99

Port        Vlans allowed and active in management domain
Fa0/1       10,20,30,40,50,99

Port        Vlans in spanning tree forwarding state and not pruned
Fa0/1       10,20,30,40,50,99
```

## Sorties réelles après natif 999 (maquette, 2026-11-29)

Le switch et le routeur ont été recollés en natif 999 (configs du dépôt, commits `0fbabb5` et suivants). Le PC admin est sur Fa0/2 (VLAN 10), le PC salon sur Fa0/5 (VLAN 30).

### T9 : switch SW1

Commande tapée : `show vlan brief`. Sortie (extrait) :

```
VLAN Name                             Status    Ports
10   ADMIN                            active    Fa0/2
20   POSTES                           active    Fa0/3
30   SALON                            active    Fa0/5, Fa0/6
40   CHAMBRE-FORTE                    active    Fa0/8
50   VESTIBULE-DMZ                    active    Fa0/7
99   GESTION                          active
999  NATIF-INUTILISE                  active
```

Capture : [T9-switch-vlan-brief-natif-999](../captures/T9-switch-vlan-brief-natif-999.png).

Commande tapée : `show interfaces FastEthernet0/1 switchport`. Extrait, avant le recollage du routeur :

```
Administrative Mode: trunk
Negotiation of Trunking: Off
Trunking Native Mode VLAN: 999 (NATIF-INUTILISE)
Trunking VLANs Enabled: 10,20,30,40,50,99
Operational Mode: down
```

Le trunk est « down » parce que le routeur n'était pas encore configuré. Capture : [T9-switch-fa0-1-switchport-natif-999](../captures/T9-switch-fa0-1-switchport-natif-999.png).

Commande tapée : `show interfaces trunk`, après le recollage du routeur. Sortie :

```
Port        Mode         Encapsulation  Status        Native vlan
Fa0/1       on           802.1q         trunking      999

Port        Vlans allowed on trunk
Fa0/1       10,20,30,40,50,99

Port        Vlans allowed and active in management domain
Fa0/1       10,20,30,40,50,99

Port        Vlans in spanning tree forwarding state and not pruned
Fa0/1       10,20,30,40,50,99
```

Capture : [T9-switch-trunk-fa0-1-natif-999](../captures/T9-switch-trunk-fa0-1-natif-999.png). La sortie vide prise avant le routeur est conservée : [T9-switch-trunk-avant-routeur](../captures/T9-switch-trunk-avant-routeur.png).

Statut : **en cours**. Fa0/1 est validé (trunk, natif 999, VLAN autorisés). Fa0/4 n'est pas testé : pas d'AP en maquette.

### T8 : PC admin (VLAN 10)

Commande tapée sur le PC admin : `ipconfig`. Sortie (extrait) : `IPv4 Address 10.0.10.100`, `Subnet Mask 255.255.255.0`, `Default Gateway 10.0.10.1`. Capture : [T8-pc-admin-ipconfig](../captures/T8-pc-admin-ipconfig.png).

Commandes tapées : `ping 10.0.10.1`, `ping 10.0.99.1`, `ping 10.0.99.2`. Sortie :

```
C:\>ping 10.0.10.1
Reply from 10.0.10.1: bytes=32 time<1ms TTL=255   (x4)
Ping statistics for 10.0.10.1: Packets: Sent = 4, Received = 4, Lost = 0 (0% loss)

C:\>ping 10.0.99.1
Reply from 10.0.99.1: bytes=32 time<1ms TTL=255   (x3, une à 11 ms)
Ping statistics for 10.0.99.1: Packets: Sent = 4, Received = 4, Lost = 0 (0% loss)

C:\>ping 10.0.99.2
Reply from 10.0.99.2: bytes=32 time<1ms TTL=254   (x4)
Ping statistics for 10.0.99.2: Packets: Sent = 4, Received = 4, Lost = 0 (0% loss)
```

Capture finale : [T8-pc-admin-ping-gestion](../captures/T8-pc-admin-ping-gestion.png).


Statut : **en cours**. Routeur et gestion joignables depuis le VLAN 10. Le serveur de services n'existe pas encore en maquette. Écart : le PC admin de la maquette reçoit son adresse par DHCP (10.0.10.100), alors que D8.4 prévoit une adresse fixe pour le PC fixe ; à reprendre sur matériel réel.

### T2 et T3 : PC salon (VLAN 30)

Commande tapée sur le PC salon (Fa0/5) : `ipconfig`. Sortie (extrait) : `IPv4 Address 10.0.30.100`, `Default Gateway 10.0.30.1`. Capture : [T3-pc-salon-ipconfig](../captures/T3-pc-salon-ipconfig.png).

Commandes tapées : `ping 10.0.10.1`, `ping 10.0.20.1`, `ping 10.0.40.1`, `ping 10.0.99.1`. Sortie de chacune :

```
Reply from 10.0.30.1: Destination host unreachable.
Reply from 10.0.30.1: Destination host unreachable.
Reply from 10.0.30.1: Destination host unreachable.
Reply from 10.0.30.1: Destination host unreachable.

Packets: Sent = 4, Received = 0, Lost = 4 (100% loss)
```

Captures : [T2-T3-pc-salon-ping-refuse-vlan10-20](../captures/T2-T3-pc-salon-ping-refuse-vlan10-20.png) et [T2-T3-pc-salon-ping-refuse-vlan40-99](../captures/T2-T3-pc-salon-ping-refuse-vlan40-99.png).

Commande tapée sur le routeur : `show access-lists ACL-V30-IN`. Sortie (extrait) :

```
permit udp any eq bootpc any eq bootps (2 match(es))
deny ip 10.0.30.0 0.0.0.255 10.0.0.0 0.0.255.255 (16 match(es))
permit ip 10.0.30.0 0.0.0.255 any
deny ip any any
```

Le compteur de 16 correspond aux 4 pings × 4 paquets. Capture : [T2-T3-access-lists-v30-natif-999](../captures/T2-T3-routeur-acl-v30-compteur-16-natif-999.png).

Statut T2 : **en cours**, inchangé (journalisation non disponible en maquette). Statut T3 : **en cours**. Le refus vers les VLAN 10, 20, 40, 50 et 99 est vérifié après le recollage. Le refus vers le réseau de la maison est vérifié pour `192.168.0.0/16` : `ping 192.168.0.1` depuis le salon, compteur propre de 4 matches sur la ligne `deny` correspondante, les autres lignes à 0. « Internet répond » n'est pas testable en maquette.

Pings lancés précédemment vers `172.16.0.1` : refusés, mais les compteurs de ce test ne sont pas propres (8 matches sur 192.168 et 172.16, +4 sur le bloc 10.0.0.0/16). Un test propre sur `172.16.0.0/12` reste à faire pour fermer ce point.

Capture de la sortie propre : `show access-lists ACL-V30-IN` après `clear access-list counters ACL-V30-IN` et un seul `ping 192.168.0.1`.

### Routeur après recollage : natif 999 sur Gi0/0.999

Première tentative : `encapsulation dot1Q 999 native` sur l'interface physique `GigabitEthernet0/0`. Packet Tracer la refuse (`% Invalid input detected`). Le routeur est resté en natif 1 : le bloc `Gi0/0` ne contenait pas la ligne.

Correction : le mot-clé `native` se met sur une sous-interface, ici `GigabitEthernet0/0.999`, sans adresse IP. Le fichier `configs/routeur-2911-packet-tracer.txt` est corrigé en conséquence.

Commande tapée sur le routeur : `show ip interface brief`. Sortie (extrait) :

```
GigabitEthernet0/0       unassigned   YES unset  up   up
GigabitEthernet0/0.10    10.0.10.1    YES manual up   up
...
GigabitEthernet0/0.99    10.0.99.1    YES manual up   up
GigabitEthernet0/0.999   unassigned   YES unset  up   up
```

Capture : [routeur-interfaces-natif-999](../captures/T9-routeur-interfaces-natif-999.png).

Vérification de la config : `show running-config` affiche le bloc `Gi0/0.999` avec `encapsulation dot1Q 999 native` et `no ip address`. Capture : [routeur-running-config-gi0-0-999](../captures/T9-routeur-running-config-natif-999.png).

Côté switch, `show interfaces trunk` (Fa0/1) confirme le trunk en natif 999, sans différence de natif. Le natif 999 est donc testé des deux côtés du lien Fa0/1 ↔ Gi0/0. Les captures `mise-en-place-routeur-interfaces.png` et `mise-en-place-routeur-acl-v30-avant-test.png` datent de la mise en place, avant le natif 999.

### Ports du switch : port-security et états (2026-11-29)

Commande tapée sur le switch : `show port-security`. Sortie :

```
Secure Port  MaxSecureAddr  CurrentAddr  SecurityViolation  Security Action
Fa0/2        2              1            0                  Restrict
Fa0/3        1              0            0                  Restrict
Fa0/5        1              1            0                  Restrict
Fa0/6        1              0            0                  Restrict
Fa0/7        2              0            0                  Restrict
Fa0/8        1              0            0                  Restrict
```

Les limites correspondent à la config : 2 adresses sur les ports 2 et 7, 1 sur les autres. Capture : [T9-switch-port-security](../captures/T9-switch-port-security.png).

Commande tapée : `show interfaces status`. Sortie (extrait) :

```
Fa0/1    TRUNK-ROUTEUR      connected     trunk
Fa0/2    PC-FIXE-ADMIN      connected     10
Fa0/3    POSTE-FILAIRE      notconnect    20
Fa0/4    TRUNK-POINT-ACCES  notconnect    trunk
Fa0/5    SALON              connected     30
Fa0/6    SALON              notconnect    30
Fa0/7    VESTIBULE-DMZ      notconnect    50
Fa0/8    CHAMBRE-FORTE      notconnect    40
Fa0/9 à Fa0/24, Gig0/1, Gig0/2   LIBRE   disabled   1
```

Les ports libres sont désactivés, comme prévu. Capture : [T9-switch-interfaces-status](../captures/T9-switch-interfaces-status.png).

### T3 : ping vers le VLAN 50 (2026-11-29)

Commande tapée sur le PC salon : `ping 10.0.50.1`. Sortie :

```
Reply from 10.0.30.1: Destination host unreachable.   (x4)

Packets: Sent = 4, Received = 0, Lost = 4 (100% loss)
```

Capture : [T3-pc-salon-ping-refuse-vlan50](../captures/T3-pc-salon-ping-refuse-vlan50.png).

Compteur propre (2026-12-01) : après `clear access-list counters ACL-V30-IN`, un seul `ping 10.0.50.1` depuis le PC salon, puis :

```
show access-lists ACL-V30-IN
```

Sortie (extrait) :

```
deny ip 10.0.30.0 0.0.0.255 10.0.0.0 0.0.255.255 (4 match(es))
```

Les autres lignes restent à 0 : un seul ping de 4 paquets, refusé. Conclusion : le refus vers le VLAN 50 est confirmé sur un compteur propre.

### Sorties réelles : T4, T5, T7 (maquette, 2026-12-01)

**T4 : PC2 (VLAN 20, 10.0.20.100, DHCP).** Compteur remis à zéro (`clear access-list counters ACL-V20-IN`), puis un ping vers chacun de 10.0.10.1, 10.0.30.1, 10.0.40.1, 10.0.50.1 et 10.0.99.1. Sortie du routeur :

```
show access-lists ACL-V20-IN
    permit udp any eq bootpc any eq bootps
    permit udp 10.0.20.0 0.0.0.255 host 10.0.20.1 eq domain
    deny ip 10.0.20.0 0.0.0.255 192.168.0.0 0.0.255.255
    deny ip 10.0.20.0 0.0.0.255 172.16.0.0 0.15.255.255
    ...
    deny ip 10.0.20.0 0.0.0.255 10.0.0.0 0.0.255.255 (20 match(es))
    permit ip 10.0.20.0 0.0.0.255 any
    deny ip any any
```

Le refus vers le bloc interne compte 20 = 5 pings × 4 paquets. Le DNS vers le routeur est la seule exception à « aucun service ».

Captures : [T4-pc2-pings-1](../captures/T4-pc2-ping-refuse-vlan10-30-40.png), [T4-pc2-pings-2](../captures/T4-pc2-ping-refuse-vlan50-99.png), [T4-acl-v20-compteur](../captures/T4-acl-v20-compteur.png).

**T5 : PC_VESTIBULE (VLAN 50, 10.0.50.30).** Compteur remis à zéro, puis un ping vers 10.0.10.1, 10.0.20.1, 10.0.30.1, 10.0.40.1 et 10.0.99.1. Tous refusés. Sortie du routeur :

```
show access-lists ACL-V50-IN
    permit tcp 10.0.50.0 0.0.0.255 10.0.10.0 0.0.0.255 established
    deny ip 10.0.50.0 0.0.0.255 10.0.0.0 0.0.255.255 (20 match(es))
    permit udp host 10.0.50.10 eq 51820 any
    deny ip any any
```

Captures : [T5-vestibule-pings-1](../captures/T5-pc-vestibule-ping-refuse-vlan10-20-30.png), [T5-vestibule-pings-2](../captures/T5-pc-vestibule-ping-refuse-vlan40-99.png), [T5-acl-v50-compteur](../captures/T5-acl-v50-compteur.png).

**T7 : chambre forte (VLAN 40, 10.0.40.30).**
- PC_ADMIN, `ping 10.0.40.30` : 4 réponses au second essai. Le premier paquet est perdu, c'est la résolution ARP. Test positif réussi.
- PC_CHAMBRE_FORTE, `ping 10.0.10.1` : `Reply from 10.0.40.1: Destination host unreachable` (4 fois). Refus, seule la réponse à l'admin est autorisée.
- PC2 (VLAN 20), `ping 10.0.40.30` : `Reply from 10.0.20.1: Destination host unreachable` (4 fois). Refus.
- PC_SALON (VLAN 30), `ping 10.0.40.30` : `Reply from 10.0.30.1: Destination host unreachable` (4 fois). Refus.
- PC_VESTIBULE (VLAN 50) vers 10.0.40.1 : refus, déjà compté dans T5.

Captures : [T7-admin-vers-chambre-forte](../captures/T7-admin-vers-chambre-forte.png), [T7-chambre-forte-vers-admin-refuse](../captures/T7-chambre-forte-vers-admin-refuse.png), [T7-pc2-vers-chambre-forte-refuse](../captures/T7-pc2-vers-chambre-forte-refuse.png), [T7-salon-vers-chambre-forte-refuse](../captures/T7-salon-vers-chambre-forte-refuse.png).

### Sorties réelles : T6 (SSH, maquette, 2026-12-01)

Depuis PC_ADMIN (VLAN 10), `ssh -l admin 10.0.99.2` et `ssh -l admin 10.0.99.1` : connexion réussie (invite `SW1>` et `sentinelle-routeur>`).

Depuis PC2 (VLAN 20) et PC_SALON (VLAN 30), les mêmes commandes : `% Connection timed out; remote host not responding`, pour le switch comme pour le routeur.

Captures : [T6-ssh-admin-vers-switch](../captures/T6-ssh-admin-vers-switch.png), [T6-ssh-pc2-vers-switch-refuse](../captures/T6-ssh-pc2-vers-switch-refuse.png), [T6-ssh-salon-vers-switch-refuse](../captures/T6-ssh-salon-vers-switch-refuse.png), [T6-ssh-admin-vers-routeur](../captures/T6-ssh-admin-vers-routeur.png), [T6-ssh-salon-vers-routeur-refuse](../captures/T6-ssh-salon-vers-routeur-refuse.png), [T6-ssh-pc2-vers-routeur-refuse](../captures/T6-ssh-pc2-vers-routeur-refuse.png).

Les pings de T6 (10.0.99.1 depuis VLAN 10, 20 et 30) sont dans les captures T8 et T4, et dans T2-T3.

Hors maquette : Winbox (outil MikroTik) et accès web (`no ip http server` sur le switch).

## 3. Dépendances et limites des tests

- Les tests T3 à T10 dépendent du plan d'adressage (plan validé, voir `04-adressage.md`) et de la liste des services ouverts au salon (à trancher).
- T1 et T10 : le double NAT de la box complique la vérification (voir `07-limites.md`).
- T12 : le sniffer n'est pas branché ; capture limitée au lab pour l'instant.
- T5 et T7 en maquette : PC_VESTIBULE (Fa0/7) et PC_CHAMBRE_FORTE (Fa0/8) branchés et testés (voir « Sorties réelles : T4, T5, T7 »). T6 : pings et SSH validés (voir « Sorties réelles : T6 »). Pas de machine en VLAN 99 : les pings se font depuis les PC des autres VLAN.
- T19 et T20 : le disque dédié à la sauvegarde n'est pas choisi.
- Les critères T1 à T22 restent à valider par l'utilisateur.

## 4. Ce qui manque dans la maquette Packet Tracer

- PC en VLAN 50 : branché (Fa0/7), tests T5 faits.
- Serveur en VLAN 40 : pas encore installé. Le PC de la chambre forte (Fa0/8) n'a aucun service, donc T14 et T16 restent non testables.
- Serveur côté Internet et box : hors maquette, volontairement (partie maison, hors Sentinelle) ; T1 et la sortie Internet ne se vérifient pas en maquette.
- Point d'accès EAP225 : non testable en Packet Tracer (menus et multi-SSID propres au matériel).
- Wi-Fi VLAN : pas de test des SSID vers VLAN 20 et 30 (limite L2 de `07-limites.md`).
