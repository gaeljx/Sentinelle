# Exemple pédagogique, pas encore testé sur matériel réel.
# MikroTik hEX (RB750Gr3), RouterOS 7. Plan : docs/04-adressage.md, règles : docs/05-regles.md
# ether1 = WAN (vers la box, client DHCP). ether2 = trunk 802.1Q vers le switch (port 1).
# Secrets = espaces réservés (CHANGE-ME) : à saisir sur l'équipement, jamais dans ce fichier.
# AVANT APPLICATION : remplacer chaque CHANGE-ME (mot de passe de l'utilisateur admin) sur l'équipement ou dans une copie locale hors dépôt ; ne jamais enregistrer la valeur dans le dépôt.
#
# === PROCÉDURE D'INSTALLATION ET DE SECOURS (à lire avant d'importer) ===
# 1. Remise à zéro, à lancer À LA MAIN avant l'import, depuis un accès console ou un PC branché sur ether3
#    (ne jamais l'écrire dans le script : il se remettrait à zéro à chaque import) :
#    /system reset-configuration no-defaults=yes skip-backup=yes
# 2. Import sur configuration vide : PC sur ether3 (Winbox par adresse MAC), envoyer le fichier, puis /import file-name=routeur-mikrotik-routeros.rsc
#    Autre voie : switch configuré d'abord, PC sur le port 2 du switch (VLAN 10) ; après l'import, le PC reçoit 10.0.10.x
#    et joint le routeur en SSH ou Winbox.
# 3. ether3 à ether5 et l'accès MAC-Winbox restent actifs tant que l'accès SSH/Winbox depuis le VLAN 10 n'est pas validé.
#    Leurs lignes de désactivation sont en commentaire plus bas : à activer après validation.
# 4. SSH et Winbox restent autorisés depuis le bloc admin (10.0.10.0/24).
# 5. Plan de retour : voir docs/10-checklist-jour-j.md, section 7.
#
# Vérifications après import (/import file-name=routeur-mikrotik-routeros.rsc) :
#   /interface vlan print                     -> 6 interfaces VLAN (10, 20, 30, 40, 50, 99) sur ether2
#   /ip address print                         -> 6 adresses en .1 + adresse WAN reçue de la box
#   /ip dhcp-server lease print               -> baux dans .100-.199 pour les VLAN 10, 20, 30
#   /ip firewall filter print stats           -> compteurs des règles de refus qui augmentent
#   /ip firewall nat print                    -> masquerade + dst-nat 51820/UDP vers 10.0.50.10
#   /log print where topics~"firewall"        -> refus journalisés (préfixes DENY-INPUT, DENY-FWD)
#   /ip service print                         -> ssh et winbox limités à 10.0.10.0/24, le reste désactivé

# --- Interfaces VLAN sur le trunk (ether2) ---
# NOTE : le switch a le natif 999 ; le hEX n'a aucun VLAN natif configuré, donc aucun trafic sans étiquette n'est attendu sur ether2. Rien à aligner tant que le trunk reste étiqueté.
# CHOIX : interfaces VLAN directement sur ether2, sans bridge (un seul lien, routage simple). Pas de VLAN filtering dans ce script.
/interface vlan
add name=vlan10-admin    vlan-id=10 interface=ether2
add name=vlan20-postes   vlan-id=20 interface=ether2
add name=vlan30-salon    vlan-id=30 interface=ether2
add name=vlan40-forte    vlan-id=40 interface=ether2
add name=vlan50-vestibule vlan-id=50 interface=ether2
add name=vlan99-gestion  vlan-id=99 interface=ether2

# Ports inutilisés : à désactiver seulement APRÈS validation de l'accès d'administration (voir procédure en tête)
# /interface ethernet
# set ether3 disabled=yes
# set ether4 disabled=yes
# set ether5 disabled=yes

# --- Listes d'interfaces ---
/interface list
add name=WAN
add name=LAN
/interface list member
add list=WAN interface=ether1
add list=LAN interface=vlan10-admin
add list=LAN interface=vlan20-postes
add list=LAN interface=vlan30-salon
add list=LAN interface=vlan40-forte
add list=LAN interface=vlan50-vestibule
add list=LAN interface=vlan99-gestion

# --- Adresses : passerelle .1 de chaque plage ---
/ip address
add address=10.0.10.1/24 interface=vlan10-admin     comment="ADMIN"
add address=10.0.20.1/24 interface=vlan20-postes    comment="POSTES"
add address=10.0.30.1/24 interface=vlan30-salon     comment="SALON"
add address=10.0.40.1/24 interface=vlan40-forte     comment="CHAMBRE-FORTE"
add address=10.0.50.1/24 interface=vlan50-vestibule comment="VESTIBULE-DMZ"
add address=10.0.99.1/24 interface=vlan99-gestion   comment="GESTION"

# --- WAN : adresse et route par défaut reçues de la box (inconnues à ce jour, hors du bloc interne) ---
/ip dhcp-client
add interface=ether1 add-default-route=yes use-peer-dns=yes use-peer-ntp=no disabled=no comment="WAN-VERS-BOX"

# --- DHCP : pools et serveurs pour les VLAN 10, 20, 30 ; aucun pour 40, 50, 99 (adresses fixes) ---
/ip pool
add name=pool-vlan10 ranges=10.0.10.100-10.0.10.199
add name=pool-vlan20 ranges=10.0.20.100-10.0.20.199
add name=pool-vlan30 ranges=10.0.30.100-10.0.30.199
/ip dhcp-server
add name=dhcp-vlan10 interface=vlan10-admin  address-pool=pool-vlan10 lease-time=8h disabled=no
add name=dhcp-vlan20 interface=vlan20-postes address-pool=pool-vlan20 lease-time=8h disabled=no
add name=dhcp-vlan30 interface=vlan30-salon  address-pool=pool-vlan30 lease-time=2h disabled=no
/ip dhcp-server network
# DNS provisoire : le routeur (Pi-hole non tranché, voir D4)
add address=10.0.10.0/24 gateway=10.0.10.1 dns-server=10.0.10.1
add address=10.0.20.0/24 gateway=10.0.20.1 dns-server=10.0.20.1
add address=10.0.30.0/24 gateway=10.0.30.1 dns-server=10.0.30.1
# Réservations (adresses MAC à saisir sur l'équipement) :
# (remplacer <MAC-...> par l'adresse MAC réelle, relevée sur la machine)
# /ip dhcp-server lease add server=dhcp-vlan10 address=10.0.10.11 mac-address=<MAC-DE-LA-VM-KALI> comment="Kali"
# Le PC fixe (.10), Samba (.20) et Jellyfin (.21) sont en adresses fixes sur le PC fixe : pas de réservation. Seule Kali est réservée (par adresse MAC).
# DNS : le routeur relaie vers le DNS appris de la box (use-peer-dns=yes sur le client DHCP WAN)
/ip dns
set allow-remote-requests=yes

# --- Listes d'adresses ---
/ip firewall address-list
add list=net-admin    address=10.0.10.0/24
add list=net-postes   address=10.0.20.0/24
add list=net-salon    address=10.0.30.0/24
add list=net-forte    address=10.0.40.0/24
add list=net-vestibule address=10.0.50.0/24
add list=net-gestion  address=10.0.99.0/24
add list=sentinelle   address=10.0.0.0/16
# invités : réseaux privés de la box (la maison). 10.0.0.0/8 est découpé pour exclure le bloc interne (Sentinelle)
add list=net-maison   address=192.168.0.0/16
add list=net-maison   address=172.16.0.0/12
add list=net-maison   address=10.1.0.0/16
add list=net-maison   address=10.2.0.0/15
add list=net-maison   address=10.4.0.0/14
add list=net-maison   address=10.8.0.0/13
add list=net-maison   address=10.16.0.0/12
add list=net-maison   address=10.32.0.0/11
add list=net-maison   address=10.64.0.0/10
add list=net-maison   address=10.128.0.0/9

# --- Pare-feu : deny by default, refus journalisés (deny by default) ---
# CHOIX : règle finale drop + log > accept par défaut (tout flux non prévu est bloqué et visible)
/ip firewall filter
# Trafic vers le routeur (chaîne input)
add chain=input action=accept connection-state=established,related,untracked comment="input: retours"
add chain=input action=drop connection-state=invalid comment="input: invalides"
add chain=input action=accept protocol=udp dst-port=67 in-interface-list=LAN comment="input: DHCP"
add chain=input action=accept protocol=udp dst-port=53 in-interface=vlan10-admin comment="input: DNS admin"
add chain=input action=accept protocol=udp dst-port=53 in-interface=vlan20-postes comment="input: DNS postes"
add chain=input action=accept protocol=udp dst-port=53 in-interface=vlan30-salon comment="input: DNS salon"
add chain=input action=accept protocol=udp dst-port=53 in-interface=vlan40-forte comment="input: DNS chambre forte"
add chain=input action=accept protocol=tcp dst-port=53 in-interface=vlan10-admin comment="input: DNS TCP admin"
add chain=input action=accept protocol=tcp dst-port=53 in-interface=vlan20-postes comment="input: DNS TCP postes"
add chain=input action=accept protocol=tcp dst-port=53 in-interface=vlan30-salon comment="input: DNS TCP salon"
add chain=input action=accept protocol=tcp dst-port=53 in-interface=vlan40-forte comment="input: DNS TCP chambre forte"
# gestion + R4 : administration depuis l'admin seulement (SSH 22, Winbox 8291, ping)
add chain=input action=accept protocol=icmp in-interface=vlan10-admin src-address-list=net-admin comment="input: ping admin"
add chain=input action=accept protocol=tcp dst-port=22,8291 in-interface=vlan10-admin src-address-list=net-admin comment="input: SSH+Winbox admin"
add chain=input action=drop log=yes log-prefix="DENY-INPUT " comment="input: refus final (deny by default)"

# Trafic traversant le routeur (chaîne forward)
add chain=forward action=accept connection-state=established,related,untracked comment="fwd: retours"
add chain=forward action=drop connection-state=invalid comment="fwd: invalides"
# entrée unique : entrée unique, seulement le port VPN redirigé vers le vestibule
add chain=forward action=accept connection-nat-state=dstnat protocol=udp dst-address=10.0.50.10 dst-port=51820 in-interface-list=WAN comment="fwd: entrée unique entree VPN"
# invités : le salon et les postes n'atteignent pas le réseau de la maison, avant toute règle d'accès
add chain=forward action=drop src-address-list=net-salon dst-address-list=net-maison log=yes log-prefix="DENY-MAISON " comment="fwd: salon vers maison (invités)"
add chain=forward action=drop src-address-list=net-postes dst-address-list=net-maison log=yes log-prefix="DENY-MAISON " comment="fwd: postes vers maison (invités)"
# Le salon et les postes n'atteignent pas non plus le bloc interne (avant « vers WAN »).
# Les permits « services utiles » des postes (R9) sont à insérer AVANT ces deux drops.
add chain=forward action=drop src-address-list=net-salon dst-address-list=sentinelle log=yes log-prefix="DENY-INTERNE " comment="fwd: salon vers bloc interne (invités)"
add chain=forward action=drop src-address-list=net-postes dst-address-list=sentinelle log=yes log-prefix="DENY-INTERNE " comment="fwd: postes vers bloc interne (invités)"
# Pas d'accès de l'admin à la box. Page d'administration de la box : permit explicite, désactivé par défaut.
# add chain=forward action=accept protocol=tcp src-address-list=net-admin dst-address=<adresse de la box> dst-port=80 comment="fwd: admin vers page de la box"
add chain=forward action=drop src-address-list=net-admin dst-address-list=net-maison log=yes log-prefix="DENY-MAISON " comment="fwd: admin vers maison"
# Admin : gestion (R6), chambre forte (R5), Internet (R7, CHOIX D'EXEMPLE)
add chain=forward action=accept src-address-list=net-admin dst-address-list=net-gestion comment="fwd: admin vers gestion"
add chain=forward action=accept src-address-list=net-admin dst-address-list=net-forte comment="fwd: admin vers chambre forte"
# Règle 8 : CHOIX D'EXEMPLE : l'admin atteint le vestibule en SSH (22) et port 2222 seulement, le reste est refusé par le refus final
add chain=forward action=accept protocol=tcp dst-port=22,2222 src-address-list=net-admin dst-address-list=net-vestibule comment="fwd: admin vers vestibule SSH+2222 (regle 8, CHOIX D'EXEMPLE)"
add chain=forward action=accept src-address-list=net-admin out-interface-list=WAN comment="fwd: admin vers Internet (regle 7, CHOIX D'EXEMPLE)"
# R20 : Prometheus vers le PC fixe, port 9100 seulement
add chain=forward action=accept protocol=tcp src-address=10.0.40.14 dst-address=10.0.10.10 dst-port=9100 comment="fwd: supervision 9100"
# R20 : Prometheus (10.0.40.14) vers Node Exporter (10.0.40.18) reste dans le VLAN 40 : pas de passage par le routeur, aucune règle forward nécessaire.
# Postes (R9 à 11) : services utiles à compléter, Internet (R11, CHOIX D'EXEMPLE)
# add chain=forward action=accept protocol=tcp src-address-list=net-postes dst-address=<service> dst-port=<port> comment="fwd: services utiles postes"
add chain=forward action=accept src-address-list=net-postes out-interface-list=WAN comment="fwd: postes vers Internet (regle 11, CHOIX D'EXEMPLE)"
# invités : salon, Internet seulement
add chain=forward action=accept src-address-list=net-salon out-interface-list=WAN comment="fwd: salon vers Internet (invités)"
# Vestibule (R16, CHOIX D'EXEMPLE) : seules les réponses du VPN, déjà couvertes par le suivi de connexion
# Règle 17 : CHOIX D'EXEMPLE : aucun accès aux zones internes après connexion VPN (refus final)
# Règle 18 : CHOIX D'EXEMPLE : aucun accès Internet depuis la chambre forte (refus final)
# deny by default : refus final journalisé, couvre vestibule (vestibule), gestion, chambre forte, maison et la R22
add chain=forward action=drop log=yes log-prefix="DENY-FWD " comment="fwd: refus final (deny by default, vestibule, gestion, chambre forte, maison)"

# --- NAT ---
/ip firewall nat
add chain=srcnat action=masquerade out-interface-list=WAN comment="sortie Internet"
# entrée unique : la box redirige 51820/UDP vers l'adresse WAN du routeur (bail WAN réservé côté box), le routeur le passe au VPN du vestibule
add chain=dstnat action=dst-nat protocol=udp dst-port=51820 in-interface-list=WAN to-addresses=10.0.50.10 to-ports=51820 comment="entree unique VPN"

# --- Journaux vers Syslog de la chambre forte (R19) ---
/system logging action
add name=syslog-forte target=remote remote=10.0.40.13 remote-port=514
/system logging
add topics=firewall action=syslog-forte
add topics=info action=syslog-forte
add topics=warning action=syslog-forte
add topics=error action=syslog-forte

# --- Durcissement de l'administration ---
/ip service
set telnet disabled=yes
set ftp disabled=yes
set www disabled=yes
set www-ssl disabled=yes
set api disabled=yes
set api-ssl disabled=yes
set ssh address=10.0.10.0/24
set winbox address=10.0.10.0/24
/ip neighbor discovery-settings
set discover-interface-list=none
# MAC-Server et MAC-Winbox : à désactiver seulement APRÈS validation de l'accès SSH/Winbox depuis le VLAN 10 (voir procédure en tête)
# /tool mac-server
# set allowed-interface-list=none
# /tool mac-server mac-winbox
# set allowed-interface-list=none
# IPv6 coupé (aucune règle IPv6 dans ce plan)
/ipv6 settings
set disable-ipv6=yes
/system identity
set name=sentinelle-routeur
# Mot de passe : à saisir sur l'équipement (valeur CHANGE-ME non conservée dans ce fichier)
# /user set admin password="CHANGE-ME"

# --- Ce qui reste à ajouter ---
# 1. WireGuard : la redirection 51820/UDP côté box vers l'adresse WAN du routeur (pas vers 10.0.50.10), avec réservation du bail WAN côté box (page de la box, à relever).
#    Le serveur WireGuard tourne sur la machine 10.0.50.10 (vestibule), pas sur ce routeur.
# 2. Règles fines des critères T3 à T7 : liste des services utiles du VLAN 20, exceptions du VLAN 30,
#    accès après connexion VPN (R17), accès Internet de la chambre forte (R18).
# 3. Pi-hole : D4 non tranchée, puis changer dns-server dans les réseaux DHCP.
#    DNS par zone : à trancher avec Pi-hole.
# 4. Réservations DHCP avec les vraies adresses MAC (sur l'équipement).
# 5. Sauvegarde de la configuration : /system backup save et /export, hors dépôt.
# 6. Heure (NTP) et mises à jour de RouterOS.
