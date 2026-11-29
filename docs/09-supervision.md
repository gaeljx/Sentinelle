# Supervision

Statut : **conception, rien n'est déployé ni testé**.

Liens : [Architecture](02-architecture.md) · [Adressage](04-adressage.md) · [Règles](05-regles.md) (règles 20 et 21) · [Tests](06-tests.md) (S14) · [Limites](07-limites.md)

## Périmètre
- PC fixe (Windows, VLAN 10) : windows_exporter, configuré sur le port 9100
- Second PC (Linux, chambre forte, 10.0.40.18) : Node Exporter, port 9100
- Hors supervision : portable, téléphone, appareils de la famille

## Port 9100
Le port 9100 est celui de Node Exporter (Linux). windows_exporter écoute par défaut sur un autre port (9182) : sur le PC fixe, il est donc **configuré sur 9100** pour garder une seule règle de pare-feu (règles 20 et 21 de `05-regles.md`, critère S14).
- Option de lancement : `--web.listen-address=":9100"` (ou le paramètre équivalent de l'installateur : à vérifier sur la version installée).
- Contrôle après installation : le port 9100 répond depuis Prometheus (10.0.40.14) seulement.

## Besoins et sources

| Besoin (question) | Donnée | Source | Format | Mise à jour | Si anormal |
|---|---|---|---|---|---|
| Est-ce que tout tourne ? | CPU, RAM, disque | windows_exporter (PC fixe), Node Exporter (serveur) | Métriques | 1 min | Alerte ntfy |
| Le PC fixe chauffe-t-il ? | Température | windows_exporter ou LibreHardwareMonitor | Métriques | 1 min | Alerte si seuil |
| Y a-t-il une attaque ? | Alertes Suricata | eve.json | Logs | Temps réel | Alerte immédiate |
| Qui a été banni ? | IP bloquées | CrowdSec | Logs | 1 h | Consulter |
| La sauvegarde a-t-elle réussi ? | Statut Restic | Script → fichier texte | Métrique | 1 jour | Alerte si échec |
| Qu'est-ce qui s'est passé ? | Événements | Syslog | Logs | Temps réel | Consulter |

## Design de la page principale
- Haut : états des services (vert / rouge)
- Milieu : jauges (CPU, RAM, température) et graphe de trafic
- Sous-pages : logs et tableaux (sécurité, trafic)

## Journal
### 2026-11-07
- Premier jet des besoins et des sources.
