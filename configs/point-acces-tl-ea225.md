# Point d'accès TP-Link EAP225 : réglages d'exemple

Exemple pédagogique, pas encore testé sur matériel réel.

> **Réserve importante** : ces réglages décrivent l'**intention**. Les noms exacts des menus et des champs dépendent de l'interface graphique du TP-Link EAP225 (mode autonome ou contrôleur Omada) et de la version du micrologiciel. **À confirmer sur le matériel** au jour J. Ce point est le seul de la chaîne qui ne peut pas être validé en Packet Tracer (voir `../docs/07-limites.md`, L2).

Plan d'adressage : [`../docs/04-adressage.md`](../docs/04-adressage.md). Port du switch : port 4 (trunk VLAN 20, 30, 99), voir `switch-2960-packet-tracer.txt`.

## Réseaux Wi-Fi

| Réseau (SSID d'exemple) | VLAN | Plage | Sécurité | Isolation des clients |
|---|---|---|---|---|
| SENTINELLE-POSTES | 20 | 10.0.20.0/24 | WPA2-PSK ou WPA3 (selon prise en charge), phrase `CHANGE-ME` | non |
| SENTINELLE-SALON | 30 | 10.0.30.0/24 | WPA2-PSK ou WPA3, phrase `CHANGE-ME` (différente de la précédente) | oui (invités gérés, Internet seulement, invités) |

- Le DHCP est fourni par le routeur (pools 20 et 30), pas par le point d'accès.
- Pas de SSID pour les VLAN 10, 40, 50 et 99 : jamais de Wi-Fi vers l'admin, la chambre forte, le vestibule ou la gestion (gestion).
- Les noms de réseau sont des exemples : ne pas y mettre d'information personnelle.

## Gestion du point d'accès

| Réglage | Valeur |
|---|---|
| VLAN de gestion | 99 (étiqueté) |
| Adresse IP | 10.0.99.3 (fixe) |
| Masque | 255.255.255.0 |
| Passerelle | 10.0.99.1 |
| Accès à l'administration | depuis le VLAN 10 seulement (le routeur bloque 20, 30 et le reste, gestion) |
| Compte administrateur | nom à choisir, mot de passe `CHANGE-ME` (à saisir sur l'équipement) |

Le point d'accès se configure **en direct sur un PC**, avant d'être branché sur le switch : PC relié directement au point d'accès, adresse IP d'usine du point d'accès (voir sa notice), sans switch ni VLAN.

À faire dans l'interface (noms de menus à confirmer) :
1. Créer les deux SSID et associer chacun à son VLAN : SENTINELLE-POSTES vers le VLAN 20, SENTINELLE-SALON vers le VLAN 30.
2. Passer l'adresse IP de gestion en statique (10.0.99.3, masque 255.255.255.0, passerelle 10.0.99.1), avec le VLAN de gestion 99. Après cette étape, le point d'accès n'est plus joignable par son adresse d'usine.
3. Activer l'isolation des clients sur le SSID salon.
4. Désactiver le WPS, l'administration par le Wi-Fi et tout accès web non chiffré si l'option existe.
5. Choisir un canal et une puissance adaptés (fonction du lieu, hors périmètre du plan).
6. Débrancher le PC, puis brancher le point d'accès sur le port 4 du switch (voir ci-dessous).

## Câblage et ordre

- Brancher le point d'accès sur le port 4 du switch seulement après application de la configuration du switch et configuration du point d'accès en direct.
- Le trunk du port 4 transporte les VLAN 20, 30 et 99 en étiqueté : aucun trafic sans étiquette n'est attendu sur ce port, donc pas de test « sans VLAN » une fois branché.

## Vérification

| Test | Résultat attendu |
|---|---|
| SSID postes vers VLAN 20 | Un appareil se connecte au SSID postes et obtient 10.0.20.x |
| Connexion à SENTINELLE-POSTES | Adresse 10.0.20.100 à .199, passerelle 10.0.20.1 |
| Connexion à SENTINELLE-SALON | Adresse 10.0.30.100 à .199, passerelle 10.0.30.1 ; Internet oui, VLAN 10, 20, 40, 50, 99 non (T3) |
| Ping de 10.0.99.3 depuis le VLAN 10 | Réponse |
| Ping de 10.0.99.3 depuis le salon ou les postes | Pas de réponse (T6) |

Rien de cela n'a été testé : à consigner dans `../docs/06-tests.md` après essai.
