# Exemple pédagogique, non testé sur matériel réel.
# MikroTik hEX (RB750Gr3), RouterOS 7. Plan : docs/04-adressage.md, règles : docs/05-regles.md
# ether1 = WAN (vers la box, client DHCP). ether2 = trunk 802.1Q vers le switch (port 1).
# Secrets = espaces réservés (CHANGE-ME) : à saisir sur l'équipement, jamais dans ce fichier.
# AVANT APPLICATION : remplacer chaque CHANGE-ME (mot de passe de l'utilisateur admin) sur l'équipement ou dans une copie locale hors dépôt ; ne jamais enregistrer la valeur dans le dépôt.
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
# CHOIX : sous-interfaces VLAN sur ether2 > bridge avec VLAN filtering (un seul lien, routage simple)
/interface vlan
add name=vlan10-admin    vlan-id=10 interface=ether2
add name=vlan20-postes   vlan-id=20 interface=ether2
add name=vlan30-salon    vlan-id=30 interface=ether2
add name=vlan40-forte    vlan-id=40 interface=ether2
add name=vlan50-vestibule vlan-id=50 interface=ether2
add name=vlan99-gestion  vlan-id=99 interface=ether2

# Ports inutilisés désactivés
/interface ethernet
set ether3 disabled=yes
set ether4 disabled=yes
set ether5 disabled=yes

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

# --- WAN : adresse et route par défaut reçues de la box (inconnues à ce jour, hors 10.0.0.0/16) ---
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
# DNS provisoire : le routeur (Pi-hole non tranché, voir décision 4)
add address=10.0.10.0/24 gateway=10.0.10.1 dns-server=10.0.10.1
add address=10.0.20.0/24 gateway=10.0.20.1 dns-server=10.0.20.1
add address=10.0.30.0/24 gateway=10.0.30.1 dns-server=10.0.30.1
# Réservations (adresses MAC à saisir sur l'équipement) :
# (remplacer <MAC-...> par l'adresse MAC réelle, relevée sur la machine)
# /ip dhcp-server lease add server=dhcp-vlan10 address=10.0.10.10 mac-address=<MAC-DU-PC-FIXE> comment="PC fixe"
# /ip dhcp-server lease add server=dhcp-vlan10 address=10.0.10.11 mac-address=<MAC-DE-LA-VM-KALI> comment="Kali"
# Samba (10.0.10.20) et Jellyfin (10.0.10.21) : adresses fixes sur le PC fixe, pas de réservation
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
# R2 : réseaux privés de la box (la maison). 10.0.0.0/8 est découpé pour exclure 10.0.0.0/16 (Sentinelle)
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

# --- Pare-feu : deny by default, refus journalisés (R1) ---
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
# R5 + règle 4 : administration depuis l'admin seulement (SSH 22, Winbox 8291, ping)
add chain=input action=accept protocol=icmp in-interface=vlan10-admin src-address-list=net-admin comment="input: ping admin"
add chain=input action=accept protocol=tcp dst-port=22,8291 in-interface=vlan10-admin src-address-list=net-admin comment="input: SSH+Winbox admin"
add chain=input action=drop log=yes log-prefix="DENY-INPUT " comment="input: refus final (R1)"

# Trafic traversant le routeur (chaîne forward)
add chain=forward action=accept connection-state=established,related,untracked comment="fwd: retours"
add chain=forward action=drop connection-state=invalid comment="fwd: invalides"
# R3 : entrée unique, seulement le port VPN redirigé vers le vestibule
add chain=forward action=accept connection-nat-state=dstnat protocol=udp dst-address=10.0.50.10 dst-port=51820 in-interface-list=WAN comment="fwd: R3 entree VPN"
# R2 : le salon et les postes n'atteignent pas le réseau de la maison, avant toute règle d'accès
add chain=forward action=drop src-address-list=net-salon dst-address-list=net-maison log=yes log-prefix="DENY-MAISON " comment="fwd: salon vers maison (R2)"
add chain=forward action=drop src-address-list=net-postes dst-address-list=net-maison log=yes log-prefix="DENY-MAISON " comment="fwd: postes vers maison (R2)"
# Admin : gestion (règle 6), chambre forte (règle 5), Internet (règle 7, choix d'exemple)
add chain=forward action=accept src-address-list=net-admin dst-address-list=net-gestion comment="fwd: admin vers gestion"
add chain=forward action=accept src-address-list=net-admin dst-address-list=net-forte comment="fwd: admin vers chambre forte"
add chain=forward action=accept src-address-list=net-admin out-interface-list=WAN comment="fwd: admin vers Internet (choix d'exemple)"
# Règle 20 : Prometheus vers le PC fixe, port 9100 seulement
add chain=forward action=accept protocol=tcp src-address=10.0.40.14 dst-address=10.0.10.10 dst-port=9100 comment="fwd: supervision 9100"
# Postes (règles 9 à 11) : services utiles à compléter, Internet (choix d'exemple)
# add chain=forward action=accept protocol=tcp src-address-list=net-postes dst-address=<service> dst-port=<port> comment="fwd: services utiles postes"
add chain=forward action=accept src-address-list=net-postes out-interface-list=WAN comment="fwd: postes vers Internet (choix d'exemple)"
# R2 : salon, Internet seulement
add chain=forward action=accept src-address-list=net-salon out-interface-list=WAN comment="fwd: salon vers Internet (R2)"
# Vestibule (règle 16, choix d'exemple) : seules les réponses du VPN, déjà couvertes par le suivi de connexion
# R1 : refus final journalisé, couvre R4 (vestibule), R5, R6, R7 et la règle 22
add chain=forward action=drop log=yes log-prefix="DENY-FWD " comment="fwd: refus final (R1, R4, R5, R6, R7)"

# --- NAT ---
/ip firewall nat
add chain=srcnat action=masquerade out-interface-list=WAN comment="sortie Internet"
# R3 : la box redirige 51820/UDP vers le routeur, qui le passe au VPN du vestibule
add chain=dstnat action=dst-nat protocol=udp dst-port=51820 in-interface-list=WAN to-addresses=10.0.50.10 to-ports=51820 comment="entree unique VPN"

# --- Journaux vers Syslog de la chambre forte (règle 19) ---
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
/tool mac-server
set allowed-interface-list=none
/tool mac-server mac-winbox
set allowed-interface-list=none
/system identity
set name=R1
# Mot de passe : à saisir sur l'équipement (valeur CHANGE-ME non conservée dans ce fichier)
# /user set admin password="CHANGE-ME"

# --- Ce qui reste à ajouter ---
# 1. WireGuard : la redirection 51820/UDP côté box vers l'adresse WAN du routeur (page de la box, à relever).
#    Le serveur WireGuard tourne sur la machine 10.0.50.10 (vestibule), pas sur ce routeur.
# 2. Règles fines des critères S3 à S7 : liste des services utiles du VLAN 20, exceptions du VLAN 30,
#    accès après connexion VPN (règle 17), accès Internet de la chambre forte (règle 18).
# 3. Pi-hole : décision 4 non tranchée, puis changer dns-server dans les réseaux DHCP.
#    DNS par zone : à trancher avec Pi-hole.
# 4. Réservations DHCP avec les vraies adresses MAC (sur l'équipement).
# 5. Sauvegarde de la configuration : /system backup save et /export, hors dépôt.
# 6. Heure (NTP) et mises à jour de RouterOS.
