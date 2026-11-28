# Captures

Captures de la maquette Packet Tracer. Une capture par test, prise au moment du test. Pas de valeur réelle.

| Fichier | Contenu | Test |
|---|---|---|
| `PC-invite-dhcp.png` | PC invité, adresse DHCP du VLAN 30 | mise en place |
| `routeur-interfaces.png` | `show ip interface brief` | mise en place |
| `routeur-acl-v30-config.png` | `show access-lists ACL-V30-IN` avant test | mise en place |
| `routeur-dhcp-binding.png` | `show ip dhcp binding` (10.0.30.100, Automatic) | mise en place |
| `S2-ping-refuse.png` | ping refusé depuis le salon | S2 |
| `S2-access-lists.png` | compteurs de `ACL-V30-IN` | S2 |
| `S3-ping-refuse.png` | pings refusés vers les VLAN 20, 40, 50 | S3 |
| `S3-access-lists.png` | compteurs de `ACL-V30-IN` (12 match(es)) | S3 |
| `S9-switch-vlan-brief.png` | `show vlan brief` | S9 (natif 1, avant décision 10) |
| `S9-switch-fa0-4.png` | `show interfaces FastEthernet0/4 switchport` | S9 (natif 1, avant décision 10) |
| `S9-switch-trunk.png` | `show interfaces trunk` (Fa0/1 trunking, 802.1q, VLAN 10, 20, 30, 40, 50, 99) | S9 (natif 1, avant décision 10) |

À valider : trunk de Fa0/4 avec l'AP ; port-security et ports 9 à 24 non vérifiés.
