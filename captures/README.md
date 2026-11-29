# Captures

Captures de la maquette Packet Tracer. Une capture par test, prise au moment du test. Pas de valeur réelle.

| Fichier | Contenu | Test |
|---|---|---|
| `PC-invite-dhcp.png` | PC invité, adresse DHCP du VLAN 30 | mise en place |
| `routeur-interfaces.png` | `show ip interface brief` | mise en place |
| `routeur-acl-v30-config.png` | `show access-lists ACL-V30-IN` avant test | mise en place |
| `routeur-dhcp-binding.png` | `show ip dhcp binding` (10.0.30.100, Automatic) | mise en place |
| `S2-ping-refuse.png` | ping refusé depuis le salon (10.0.10.1) | S2 (natif 1, avant décision 10) |
| `S2-access-lists.png` | compteurs de `ACL-V30-IN` | S2 (natif 1, avant décision 10) |
| `S3-ping-refuse.png` | pings refusés vers les VLAN 20, 40, 50 | S3 (natif 1, avant décision 10) |
| `S3-access-lists.png` | compteurs de `ACL-V30-IN` (12 match(es)) | S3 (natif 1, avant décision 10) |
| `S9-switch-vlan-brief.png` | `show vlan brief` | S9 (natif 1, avant décision 10) |
| `S9-switch-fa0-4.png` | `show interfaces FastEthernet0/4 switchport` | S9 (natif 1, avant décision 10) |
| `S9-switch-vlan-brief-natif-999.png` | `show vlan brief`, VLAN 999 sans port | S9 (natif 999) |
| `S9-switch-fa0-1-switchport-natif-999.png` | `show interfaces FastEthernet0/1 switchport`, natif 999 | S9 (natif 999, avant routeur) |
| `S9-switch-trunk-avant-routeur.png` | `show interfaces trunk` vide, routeur pas encore configuré | S9 (historique) |
| `S9-switch-trunk-fa0-1-natif-999.png` | `show interfaces trunk`, Fa0/1 trunking, natif 999 | S9 (natif 999) |
| `S9-switch-port-security.png` | `show port-security` : limites 1 ou 2 par port, violations 0 | S9 (ports) |
| `S9-switch-interfaces-status.png` | `show interfaces status` : VLAN par port, ports 9 à 24 et Gig0/1-2 disabled | S9 (ports) |
| `S8-pc-admin-ipconfig.png` | PC admin, 10.0.10.100 (DHCP) | S8 |
| `S8-pc-admin-ping-premier-essai.png` | ping vers 10.0.99.2 : 2 pertes sur 4 (résolution ARP) | S8 (premier essai) |
| `S8-pc-admin-ping-gestion.png` | pings vers 10.0.10.1, 10.0.99.1, 10.0.99.2 : 0 % de perte | S8 |
| `S3-pc-salon-ipconfig.png` | PC salon, 10.0.30.100 (DHCP), passerelle 10.0.30.1 | S3 |
| `S2-S3-pc-salon-ping-refuse-vlan10-20.png` | pings refusés vers 10.0.10.1 et 10.0.20.1 | S2, S3 |
| `S2-S3-pc-salon-ping-refuse-vlan40-99.png` | pings refusés vers 10.0.40.1 et 10.0.99.1 | S2, S3 |
| `S3-pc-salon-ping-refuse-vlan50.png` | ping refusé vers 10.0.50.1 | S3 |
| `S2-S3-access-lists-v30-natif-999.png` | compteurs de `ACL-V30-IN` : 16 match(es) sur le bloc 10.0.0.0/16 | S2, S3 (natif 999) |
| `routeur-interfaces-natif-999.png` | `show ip interface brief` : Gi0/0.999 up/up | S9 (routeur, natif 999) |
| `routeur-running-config-gi0-0-999.png` | `show running-config` : bloc `Gi0/0.999`, native 999, sans adresse | S9 (routeur, natif 999) |
| `S3-access-lists-maison-propre.png` | `show access-lists ACL-V30-IN` après remise à zéro : 4 matches sur 192.168.0.0/16, autres lignes à 0 | S3 (maison, propre) |

Le trunk de Fa0/4 avec l'AP reste à valider.
