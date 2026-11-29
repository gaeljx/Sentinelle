# Conception : l'idée avec l'analogie de la maison

## Tableau d'analogie (maison → réseau)

| Maison | Équivalent réseau | Retenu |
|---|---|---|
| **Porte d'entrée** | Routeur Sentinelle (filtre ce qui entre) | validé |
| **Porte de sortie** | Règles de sortie du pare-feu (filtre ce qui sort) | validé |
| **Fenêtre** | Port ouvert ou service exposé (peut laisser voir l'intérieur) | validé |
| **Interphone** | Identification (authentification, clé SSH, certificat) | validé |
| **Langage** | Chiffrement (TLS, VPN) | validé |
| **Mot de code** | Mot de passe, 2FA, clé SSH | validé |
| **Étages** | VLAN (zones séparées) | validé |
| **Escalier / couloirs** | Trafic entre zones, passant par le routeur et le switch | validé |
| **Caméra** | Logs et détection (Suricata, journaux) | validé |
| **Pièces et objets** | Machines et données à protéger (PC, serveurs, fichiers) | validé |
| **Vestibule** | DMZ : zone tampon où arrivent les services exposés, isolée du reste | validé |
| **Fausse chambre forte** | Honeypot : leurre attirant, observe les intrusions sans rien protéger | validé |
| **Chambre forte** | Zone des données et services critiques (Vaultwarden, sauvegardes), accès très restreint | validé |
| **Salon** | Zone invités gérée : accès accordé par toi au cas par cas, surveillé | à trancher |

validé = retenu ; à trancher = à revoir.

**Reste ouvert** : les services accessibles aux invités (à définir quand tu auras listé tes services, VPN compris).

## Journal

### 2026-11-07
- Tableau d'analogie maison complet (14 composantes), salon à trancher, services invités à définir.
