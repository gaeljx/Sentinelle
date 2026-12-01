# Captures

Captures de la maquette Packet Tracer. Une capture par test, prise au moment du test. Pas de valeur réelle.

**Légende des appareils :** PC0 = PC invité pendant T2 et T3 (VLAN 30), puis PC admin en T8 (VLAN 10). PC1 = PC salon (VLAN 30). PC2 = PC VLAN 20. PC_VESTIBULE = VLAN 50. PC_ADMIN, PC_SALON et PC_CHAMBRE_FORTE sont les noms affichés dans les captures T6 et T7.

| Fichier | Contenu | Test |
|---|---|---|
| `mise-en-place-pc-invite-dhcp.png` | PC invité, adresse DHCP du VLAN 30 | mise en place |
| `mise-en-place-schema-maquette.png` | schéma de la maquette Packet Tracer (illustre `docs/02-architecture.md`) | mise en place |
| `mise-en-place-routeur-interfaces.png` | `show ip interface brief` | mise en place |
| `mise-en-place-routeur-acl-v30-avant-test.png` | `show access-lists ACL-V30-IN` avant test | mise en place |
| `mise-en-place-routeur-dhcp-binding.png` | `show ip dhcp binding` (10.0.30.100, Automatic) | mise en place |
| `T2-pc-invite-ping-refuse-vlan10.png` | ping refusé depuis le salon (10.0.10.1) | T2 (natif 1, avant D10) |
| `T2-routeur-acl-v30-compteur-4.png` | compteurs de `ACL-V30-IN` | T2 (natif 1, avant D10) |
| `T3-pc-invite-ping-refuse-vlan20-40-50.png` | pings refusés vers les VLAN 20, 40, 50 | T3 (natif 1, avant D10) |
| `T3-routeur-acl-v30-compteur-12.png` | compteurs de `ACL-V30-IN` (12 match(es)) | T3 (natif 1, avant D10) |
| `T9-switch-vlan-brief.png` | `show vlan brief` | T9 (natif 1, avant D10) |
| `T9-switch-fa0-4.png` | `show interfaces FastEthernet0/4 switchport` | T9 (natif 1, avant D10) |
| `T9-switch-vlan-brief-natif-999.png` | `show vlan brief`, VLAN 999 sans port | T9 (natif 999) |
| `T9-switch-fa0-1-switchport-natif-999.png` | `show interfaces FastEthernet0/1 switchport`, natif 999 | T9 (natif 999, avant routeur) |
| `T9-switch-trunk-avant-routeur.png` | `show interfaces trunk` vide, routeur pas encore configuré | T9 (historique) |
| `T9-switch-trunk-fa0-1-natif-999.png` | `show interfaces trunk`, Fa0/1 trunking, natif 999 | T9 (natif 999) |
| `T9-switch-port-security.png` | `show port-security` : limites 1 ou 2 par port, violations 0 | T9 (ports) |
| `T9-switch-interfaces-status.png` | `show interfaces status` : VLAN par port, ports 9 à 24 et Gig0/1-2 disabled | T9 (ports) |
| `T8-pc-admin-ipconfig.png` | PC admin, 10.0.10.100 (DHCP en maquette ; écart avec D8.4) | T8 |
| `T8-pc-admin-ping-gestion.png` | pings vers 10.0.10.1, 10.0.99.1, 10.0.99.2 : 0 % de perte | T8 |
| `T3-pc-salon-ipconfig.png` | PC salon, 10.0.30.100 (DHCP), passerelle 10.0.30.1 | T3 |
| `T2-T3-pc-salon-ping-refuse-vlan10-20.png` | pings refusés vers 10.0.10.1 et 10.0.20.1 | T2, T3 |
| `T2-T3-pc-salon-ping-refuse-vlan40-99.png` | pings refusés vers 10.0.40.1 et 10.0.99.1 | T2, T3 |
| `T3-pc-salon-ping-refuse-vlan50.png` | ping refusé vers 10.0.50.1 | T3 |
| `T2-T3-routeur-acl-v30-compteur-16-natif-999.png` | compteurs de `ACL-V30-IN` : 16 match(es) sur le bloc 10.0.0.0/16 | T2, T3 (natif 999) |
| `T9-routeur-interfaces-natif-999.png` | `show ip interface brief` : Gi0/0.999 up/up | T9 (routeur, natif 999) |
| `T9-routeur-running-config-natif-999.png` | `show running-config` : bloc `Gi0/0.999`, native 999, sans adresse | T9 (routeur, natif 999) |
| `T3-maison-routeur-acl-v30-compteur-4-192.168.png` | `show access-lists ACL-V30-IN` après remise à zéro : 4 matches sur 192.168.0.0/16, autres lignes à 0 | T3 (maison, propre) |
| `T4-pc2-ping-refuse-vlan10-30-40.png` | PC2 (VLAN 20) : pings vers 10.0.10.1, 10.0.30.1, 10.0.40.1, refusés | T4 (2026-12-01) |
| `T4-pc2-ping-refuse-vlan50-99.png` | PC2 (VLAN 20) : pings vers 10.0.50.1 et 10.0.99.1, refusés | T4 (2026-12-01) |
| `T4-acl-v20-compteur.png` | `show access-lists ACL-V20-IN` : 20 matches sur 10.0.0.0/16 | T4 (2026-12-01) |
| `T5-pc-vestibule-ping-refuse-vlan10-20-30.png` | PC_VESTIBULE (VLAN 50) : pings vers 10.0.10.1, 10.0.20.1, 10.0.30.1, refusés | T5 (2026-12-01) |
| `T5-pc-vestibule-ping-refuse-vlan40-99.png` | PC_VESTIBULE (VLAN 50) : pings vers 10.0.40.1 et 10.0.99.1, refusés | T5 (2026-12-01) |
| `T5-acl-v50-compteur.png` | `show access-lists ACL-V50-IN` : 20 matches sur 10.0.0.0/16 | T5 (2026-12-01) |
| `T7-admin-vers-chambre-forte.png` | PC_ADMIN : ping 10.0.40.30 réussi | T7 (2026-12-01) |
| `T7-chambre-forte-vers-admin-refuse.png` | PC_CHAMBRE_FORTE : ping 10.0.10.1 refusé | T7 (2026-12-01) |
| `T7-pc2-vers-chambre-forte-refuse.png` | PC2 (VLAN 20) : ping 10.0.40.30 refusé | T7 (2026-12-01) |
| `T7-salon-vers-chambre-forte-refuse.png` | PC_SALON (VLAN 30) : ping 10.0.40.30 refusé | T7 (2026-12-01) |
| `T6-ssh-admin-vers-switch.png` | PC_ADMIN (VLAN 10) : `ssh -l admin 10.0.99.2`, connexion réussie sur SW1 | T6 (2026-12-01) |
| `T6-ssh-pc2-vers-switch-refuse.png` | PC2 (VLAN 20) : `ssh -l admin 10.0.99.2`, délai dépassé | T6 (2026-12-01) |
| `T6-ssh-salon-vers-switch-refuse.png` | PC_SALON (VLAN 30) : `ssh -l admin 10.0.99.2`, délai dépassé | T6 (2026-12-01) |
| `T6-ssh-admin-vers-routeur.png` | PC_ADMIN (VLAN 10) : `ssh -l admin 10.0.99.1`, connexion réussie sur sentinelle-routeur | T6 (2026-12-01) |
| `T6-ssh-salon-vers-routeur-refuse.png` | PC_SALON (VLAN 30) : `ssh -l admin 10.0.99.1`, délai dépassé | T6 (2026-12-01) |
| `T6-ssh-pc2-vers-routeur-refuse.png` | PC2 (VLAN 20) : `ssh -l admin 10.0.99.1`, délai dépassé | T6 (2026-12-01) |

Le trunk de Fa0/4 avec l'AP reste à valider.
