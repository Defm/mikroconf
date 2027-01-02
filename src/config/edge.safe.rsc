# 2027-01-02 16:22:37 by RouterOS 7.25.3
# system id = 2mGoUxy6muF
#
# custom default configuration script installed
# see /system/default-configuration/custom-script/print
#
/container envs add key=AWG_CLIENT_PUB list=AWG_ENVS value="jluf42sQE6TZDVsC/r1ukz7rBzccbUEoiBUGS97rK0k="
/container envs add key=AWG_H1 list=AWG_ENVS value=3217291027-3217291088
/container envs add key=AWG_H2 list=AWG_ENVS value=2047988132-2047988169
/container envs add key=AWG_H3 list=AWG_ENVS value=1815312383-1815312430
/container envs add key=AWG_H4 list=AWG_ENVS value=4005584512-4005584569
/container envs add key=AWG_HEADER_PROTECTION_KEY list=AWG_ENVS value="6G8R7645ZbKNjKWq/MjNZrKFg2xMD+GpCfRp5f7jcs8="
/container envs add key=AWG_I1 list=AWG_ENVS value="<b 0xc10000000108ef72d8c85b6363fd00>"
/container envs add key=AWG_I2 list=AWG_ENVS value="<b 0xc20000000108ef72d8c85b6363fd00>"
/container envs add key=AWG_JC list=AWG_ENVS value=5
/container envs add key=AWG_JMAX list=AWG_ENVS value=597
/container envs add key=AWG_JMIN list=AWG_ENVS value=249
/container envs add key=AWG_LISTEN list=AWG_ENVS value=:51820
/container envs add key=AWG_LOG_LEVEL list=AWG_ENVS value=info
/container envs add key=AWG_MODE list=AWG_ENVS value=normal
/container envs add key=AWG_REMOTE list=AWG_ENVS value=c6.usetheforce.io:51821
/container envs add key=AWG_S1 list=AWG_ENVS value=67
/container envs add key=AWG_S2 list=AWG_ENVS value=73
/container envs add key=AWG_S3 list=AWG_ENVS value=81
/container envs add key=AWG_S4 list=AWG_ENVS value=16
/container envs add key=AWG_SERVER_PUB list=AWG_ENVS value="deD+I4wpdThgAnnzhcgUrSYZBUu/WKAbPRk/V9l5SjU="
/container envs add key=AWG_CLIENT_PUBS list=AWG_SERVER_ENVS value="cAP2mt6Etii4e9fwyqzDq12UBaymo8xHkvnpsgcZnUM=,dWPLWdNQmGtxU1FC+FcA/f2enojhvqqDmE/YaU5p/Gs=,CdtTVe+3+ztxK0ZU8db7Tdros2j74WYM+kE5RKKsjBk="
/container envs add key=AWG_DNS list=AWG_SERVER_ENVS value=172.17.2.1
/container envs add key=AWG_H1 list=AWG_SERVER_ENVS value=3217291027-3217291088
/container envs add key=AWG_H2 list=AWG_SERVER_ENVS value=2047988132-2047988169
/container envs add key=AWG_H3 list=AWG_SERVER_ENVS value=1815312383-1815312430
/container envs add key=AWG_H4 list=AWG_SERVER_ENVS value=4005584512-4005584569
/container envs add key=AWG_HEADER_PROTECTION_KEY list=AWG_SERVER_ENVS value="6G8R7645ZbKNjKWq/MjNZrKFg2xMD+GpCfRp5f7jcs8="
/container envs add key=AWG_I1 list=AWG_SERVER_ENVS value="<b 0xc10000000108ef72d8c85b6363fd00>"
/container envs add key=AWG_I2 list=AWG_SERVER_ENVS value="<b 0xc20000000108ef72d8c85b6363fd00>"
/container envs add key=AWG_JC list=AWG_SERVER_ENVS value=5
/container envs add key=AWG_JMAX list=AWG_SERVER_ENVS value=597
/container envs add key=AWG_JMIN list=AWG_SERVER_ENVS value=249
/container envs add key=AWG_LISTEN list=AWG_SERVER_ENVS value=:51820
/container envs add key=AWG_LOG_LEVEL list=AWG_SERVER_ENVS value=info
/container envs add key=AWG_MODE list=AWG_SERVER_ENVS value=server
/container envs add key=AWG_REMOTE list=AWG_SERVER_ENVS value=172.17.2.1:51821
/container envs add key=AWG_S1 list=AWG_SERVER_ENVS value=67
/container envs add key=AWG_S2 list=AWG_SERVER_ENVS value=73
/container envs add key=AWG_S3 list=AWG_SERVER_ENVS value=81
/container envs add key=AWG_S4 list=AWG_SERVER_ENVS value=16
/container envs add key=AWG_SERVER_PUB list=AWG_SERVER_ENVS value="deD+I4wpdThgAnnzhcgUrSYZBUu/WKAbPRk/V9l5SjU="
/interface list add comment="neighbors allowed interfaces" name=list-neighbors-lookup
/interface list add comment="WAN interfaces" name=list-untrusted
/interface list add comment="LAN interfaces" name=list-trusted
/interface list add comment="Container interfaces" name=list-containers
/interface list add comment="DHCP/NTP router input services" name=list-router-input-services
/interface list add comment="outer ingress for chain-containers-access" name=list-containers-outer
/interface list add comment="FW: drop invalid conn" name=list-drop-invalid-connections
/interface list add comment="support OSPF interfaces" name=list-ospf-bearing
/ip neighbor discovery-settings set discover-interface-list=list-neighbors-lookup
/ip dhcp-server network add address=172.16.16.128/26 comment="edge containers" dns-server=172.16.16.130 gateway=172.16.16.130 ntp-server=172.16.16.130
/ip dhcp-server network add address=192.168.0.128/28 comment="edge LAN" dns-server=192.168.0.130 gateway=192.168.0.130 ntp-server=192.168.0.130
/ip dns static add address=10.10.10.190 comment="030 A2 backup overlay" name=backup-chr-overlay.usetheforce.io type=A
/ip firewall address-list add address=46.39.51.193 comment="Home CGNAT,hcy086pz6xz.sn.mynetname.net" list=alist-fw-ssh-allow
/ip firewall address-list add address=5.189.223.116 comment=Self,e4.usetheforce.io list=alist-fw-ssh-allow
/ip firewall address-list add address=hcy086pz6xz.sn.mynetname.net comment=Home-Anna list=alist-fw-ssh-allow
/ip firewall address-list add address=192.0.2.1 comment="placeholder keep list" disabled=yes list=alist-fw-ssh-ban
/ip firewall address-list add address=192.0.2.1 comment="placeholder keep list" disabled=yes list=alist-fw-ssh-stage1
/ip firewall address-list add address=192.0.2.1 comment="placeholder keep list" disabled=yes list=alist-fw-ssh-stage2
/ip firewall address-list add address=192.0.2.1 comment="placeholder keep list" disabled=yes list=alist-fw-ssh-stage3
/ip firewall address-list add address=46.39.51.193 comment="Winbox - Home CGNAT,hcy086pz6xz.sn.mynetname.net" list=alist-fw-winbox-allow
/ip firewall address-list add address=5.189.223.116 comment="Winbox - Self,e4.usetheforce.io" list=alist-fw-winbox-allow
/ip firewall address-list add address=hcy086pz6xz.sn.mynetname.net comment="Winbox - Home-Anna" list=alist-fw-winbox-allow
/ip firewall address-list add address=192.0.2.1 comment="placeholder keep list" disabled=yes list=alist-fw-winbox-ban
/ip firewall address-list add address=192.0.2.1 comment="placeholder keep list" disabled=yes list=alist-fw-winbox-stage1
/ip firewall address-list add address=192.0.2.1 comment="placeholder keep list" disabled=yes list=alist-fw-winbox-stage2
/ip firewall address-list add address=192.0.2.1 comment="placeholder keep list" disabled=yes list=alist-fw-winbox-stage3
/ip firewall address-list add address=100.64.0.0/10 comment="RFC special" list=alist-fw-rfc-special
/ip firewall address-list add address=169.254.0.0/16 comment="RFC special" list=alist-fw-rfc-special
/ip firewall address-list add address=192.0.2.0/24 comment="RFC special" list=alist-fw-rfc-special
/ip firewall address-list add address=198.18.0.0/15 comment="RFC special" list=alist-fw-rfc-special
/ip firewall address-list add address=198.51.100.0/24 comment="RFC special" list=alist-fw-rfc-special
/ip firewall address-list add address=203.0.113.0/24 comment="RFC special" list=alist-fw-rfc-special
/ip firewall address-list add address=224.0.0.0/4 comment="RFC special" list=alist-fw-rfc-special
/ip firewall address-list add address=240.0.0.0/4 comment="RFC special" list=alist-fw-rfc-special
/ip firewall address-list add address=192.0.0.0/24 comment="RFC special" list=alist-fw-rfc-special
/ip firewall address-list add address=192.0.2.1 comment="placeholder keep list" disabled=yes list=alist-fw-empty-dummy
/ip firewall address-list add address=172.16.16.128/26 comment="edge containers" list=alist-fw-containers
/ip firewall address-list add address=192.0.2.1 comment="placeholder keep list" disabled=yes list=alist-fw-manual-block
/ip firewall address-list add address=192.0.2.1 comment="placeholder keep list" disabled=yes list=alist-fw-port-scanner-ban
/ip firewall address-list add address=192.0.2.1 comment="placeholder keep list" disabled=yes list=alist-fw-port-scanner-allow
/ip firewall address-list add address=172.17.1.2 comment="awg-proxy veth" list=alist-awg-proxy
/ip firewall address-list add address=172.17.2.2 comment="awg-proxy server veth" list=alist-awg-proxy
/ip firewall address-list add address=10.10.10.128/26 comment="030 overlay cross-allow" list=alist-fw-ssh-allow
/ip firewall address-list add address=10.10.10.128/26 comment="030 overlay cross-allow" list=alist-fw-winbox-allow
/ip firewall address-list add address=e4.usetheforce.io comment="030 edge public endpoint" list=alist-fw-ssh-allow
/ip firewall address-list add address=c4.usetheforce.io comment="030 CHR public endpoint" list=alist-fw-ssh-allow
/ip firewall address-list add address=e4.usetheforce.io comment="030 edge public endpoint" list=alist-fw-winbox-allow
/ip firewall address-list add address=c4.usetheforce.io comment="030 CHR public endpoint" list=alist-fw-winbox-allow
/ip firewall address-list add address=e4.usetheforce.io comment="030 native WireGuard IPv4 transport endpoint" list=alist-fw-awg-transport
/ip pool add name=pool-edge-lan ranges=192.168.0.131-192.168.0.134
/ip pool add name=pool-edge-containers ranges=172.16.16.140,172.16.16.150,172.16.16.160,172.16.16.170,172.16.16.180
/ip ssh set ciphers=aes-gcm,aes-ctr known-hosts-validation=no password-authentication=yes strong-crypto=yes
/ip service set ftp disabled=yes
/ip service set telnet disabled=yes
/ip service set www disabled=yes
/ip service set reverse-proxy disabled=yes
/ip service set ssh port=2223
/ip service set api disabled=yes
/ip service set api-ssl disabled=yes
/ipv6 firewall address-list add address=::1/128 comment="SSH - Loopback" list=alist-fw-ssh-allow
/ipv6 firewall address-list add address=2a11:27c0:105::981/128 comment="SSH - Self,e6.usetheforce.io" list=alist-fw-ssh-allow
/ipv6 firewall address-list add address=2a02:e00:ffec:282::1/128 comment="SSH - B&K CHR v6,c6.usetheforce.io" list=alist-fw-ssh-allow
/ipv6 firewall address-list add address=::1/128 comment="placeholder keep list" disabled=yes list=alist-fw-ssh-ban
/ipv6 firewall address-list add address=::1/128 comment="placeholder keep list" disabled=yes list=alist-fw-ssh-stage1
/ipv6 firewall address-list add address=::1/128 comment="placeholder keep list" disabled=yes list=alist-fw-ssh-stage2
/ipv6 firewall address-list add address=::1/128 comment="placeholder keep list" disabled=yes list=alist-fw-ssh-stage3
/ipv6 firewall address-list add address=::1/128 comment="Winbox - Loopback" list=alist-fw-winbox-allow
/ipv6 firewall address-list add address=2a11:27c0:105::981/128 comment="Winbox - Self,e6.usetheforce.io" list=alist-fw-winbox-allow
/ipv6 firewall address-list add address=2a02:e00:ffec:282::1/128 comment="Winbox - B&K CHR v6,c6.usetheforce.io" list=alist-fw-winbox-allow
/ipv6 firewall address-list add address=::1/128 comment="placeholder keep list" disabled=yes list=alist-fw-winbox-ban
/ipv6 firewall address-list add address=::1/128 comment="placeholder keep list" disabled=yes list=alist-fw-winbox-stage1
/ipv6 firewall address-list add address=::1/128 comment="placeholder keep list" disabled=yes list=alist-fw-winbox-stage2
/ipv6 firewall address-list add address=::1/128 comment="placeholder keep list" disabled=yes list=alist-fw-winbox-stage3
/ipv6 firewall address-list add address=e6.usetheforce.io comment="030 edge public IPv6 endpoint" list=alist-fw-ssh-allow
/ipv6 firewall address-list add address=c6.usetheforce.io comment="030 CHR public IPv6 endpoint" list=alist-fw-ssh-allow
/ipv6 firewall address-list add address=e6.usetheforce.io comment="030 edge public IPv6 endpoint" list=alist-fw-winbox-allow
/ipv6 firewall address-list add address=c6.usetheforce.io comment="030 CHR public IPv6 endpoint" list=alist-fw-winbox-allow
/ppp profile add bridge-learning=no change-tcp-mss=no comment="used by \$SECRET" local-address=0.0.0.0 name=null only-one=yes remote-address=0.0.0.0 session-timeout=1s use-compression=no use-encryption=no use-mpls=no use-upnp=no
/interface bridge add admin-mac=02:00:00:16:16:31 auto-mac=no name=docker-infrastructure-br port-cost-mode=short protocol-mode=none
/interface bridge add arp=proxy-arp name=main-infrastructure-br port-cost-mode=short protocol-mode=none
/interface ethernet set [ find default-name=ether1 ] disable-running-check=no name="wan A"
/interface veth add address=172.17.2.2/30 comment=awg-proxy-v4 container-mac-address=02:00:00:17:02:02 dhcp=no gateway=172.17.2.1 gateway6="" mac-address=02:00:00:17:02:02 name=veth-awg-proxy-v4
/interface veth add address=172.17.1.2/30,2a11:27c0:105:100::2/64 comment=awg-proxy-v6 container-mac-address=4E:34:FF:3C:88:02 dhcp=no gateway=172.17.1.1 gateway6=2a11:27c0:105:100::1 mac-address=4E:34:FF:3C:88:01 name=veth-awg-proxy-v6
/interface veth add address="" comment="Prepared edge container VETH" container-mac-address=02:00:00:16:16:40 dhcp=yes gateway="" gateway6="" mac-address=02:00:00:16:16:40 name=veth-edge-container-150
/interface veth add address="" comment="Prepared edge container VETH" container-mac-address=02:00:00:16:16:41 dhcp=yes gateway="" gateway6="" mac-address=02:00:00:16:16:41 name=veth-edge-container-160
/interface veth add address="" comment="Prepared edge container VETH" container-mac-address=02:00:00:16:16:42 dhcp=yes gateway="" gateway6="" mac-address=02:00:00:16:16:42 name=veth-edge-container-170
/interface veth add address="" comment="Prepared edge container VETH" container-mac-address=02:00:00:16:16:43 dhcp=yes gateway="" gateway6="" mac-address=02:00:00:16:16:43 name=veth-edge-container-180
/interface wireguard add comment=Amnezia listen-port=51820 mtu=1400 name=wg-unified
/container add comment="AmneziaWG proxy" dns=172.17.1.1 envlists=AWG_ENVS interface=veth-awg-proxy-v6 layer-dir="" logging=yes name=awg-obfsc-mode-n remote-image=wiktorbgu/amneziawg-proxy-mikrotik:latest-c root-dir=/awg-proxy start-on-boot=yes
/container add comment="AmneziaWG server Y_edge" dns=172.17.2.1 envlists=AWG_SERVER_ENVS interface=veth-awg-proxy-v4 layer-dir="" logging=yes name=awg-obfsc-mode-s remote-image=wiktorbgu/amneziawg-proxy-mikrotik:latest-c root-dir=/awg-proxy-server start-on-boot=yes
/disk add comment=Ramdisk slot=RAM tmpfs-max-size=100000000 type=tmpfs
/interface list member add comment="LAN neighbors lookup" interface=main-infrastructure-br list=list-neighbors-lookup
/interface list member add interface="wan A" list=list-untrusted
/interface list member add interface=main-infrastructure-br list=list-trusted
/interface list member add interface=docker-infrastructure-br list=list-containers
/interface list member add interface=docker-infrastructure-br list=list-neighbors-lookup
/interface list member add comment=main interface=main-infrastructure-br list=list-router-input-services
/interface list member add comment=docker interface=docker-infrastructure-br list=list-router-input-services
/interface list member add interface="wan A" list=list-containers-outer
/interface list member add interface=main-infrastructure-br list=list-containers-outer
/interface list member add interface=docker-infrastructure-br list=list-containers-outer
/interface list member add interface="wan A" list=list-drop-invalid-connections
/interface wireguard peers add allowed-address=10.10.10.140/32,192.168.0.128/28,192.168.90.0/24 !client-listen-port endpoint-address=e4.usetheforce.io endpoint-port=51820 interface=wg-unified name=anna persistent-keepalive=25s public-key="cAP2mt6Etii4e9fwyqzDq12UBaymo8xHkvnpsgcZnUM="
/interface wireguard peers add allowed-address=10.10.10.150/32 !client-listen-port interface=wg-unified name=iPhoneAlxr public-key="dWPLWdNQmGtxU1FC+FcA/f2enojhvqqDmE/YaU5p/Gs="
/interface wireguard peers add allowed-address=10.10.10.190/32,192.168.97.0/29 !client-listen-port endpoint-address=c6.usetheforce.io endpoint-port=51821 interface=wg-unified name=chr persistent-keepalive=25s public-key="deD+I4wpdThgAnnzhcgUrSYZBUu/WKAbPRk/V9l5SjU="
/ip address add address=5.189.223.116/24 interface="wan A" network=5.189.223.0
/ip address add address=192.168.0.130/28 comment="edge LAN gateway" interface=main-infrastructure-br network=192.168.0.128
/ip address add address=172.16.16.130/26 comment="edge container gateway" interface=docker-infrastructure-br network=172.16.16.128
/ip address add address=10.10.10.130/26 comment="Native private WG" interface=wg-unified network=10.10.10.128
/ip address add address=172.17.1.1/30 comment="030 awg backend gateway" interface=veth-awg-proxy-v6 network=172.17.1.0
/ip address add address=172.17.2.1/30 comment="030 awg server gateway" interface=veth-awg-proxy-v4 network=172.17.2.0
/ip dhcp-client add disabled=yes interface="wan A" name=client1
/ip dhcp-server add add-arp=yes address-pool=pool-edge-lan authoritative=after-2sec-delay interface=main-infrastructure-br lease-time=1d name=edge-lan-dhcp
/ip dhcp-server add add-arp=yes address-pool=pool-edge-containers authoritative=after-2sec-delay interface=docker-infrastructure-br lease-time=1d name=edge-container-dhcp
/ip dhcp-server lease add address=172.16.16.140 comment=awg-proxy mac-address=4E:34:FF:3C:88:01 server=edge-container-dhcp
/ip dhcp-server lease add address=172.16.16.150 comment="prepared veth-edge-container-150" mac-address=02:00:00:16:16:40 server=edge-container-dhcp
/ip dhcp-server lease add address=172.16.16.160 comment="prepared veth-edge-container-160" mac-address=02:00:00:16:16:41 server=edge-container-dhcp
/ip dhcp-server lease add address=172.16.16.170 comment="prepared veth-edge-container-170" mac-address=02:00:00:16:16:42 server=edge-container-dhcp
/ip dhcp-server lease add address=172.16.16.180 comment="prepared veth-edge-container-180" mac-address=02:00:00:16:16:43 server=edge-container-dhcp
/ip dns set allow-remote-requests=yes query-server-timeout=3s servers=217.10.36.5 use-doh-server=https://8.8.8.8/dns-query verify-doh-cert=yes
/ip firewall filter add action=jump chain=input comment=chain-drop-invalid connection-state=invalid in-interface-list=list-drop-invalid-connections jump-target=chain-drop-invalid
/ip firewall filter add action=jump chain=forward comment=chain-drop-invalid connection-state=invalid in-interface-list=list-drop-invalid-connections jump-target=chain-drop-invalid
/ip firewall filter add action=drop chain=chain-drop-invalid comment=chain-drop-invalid log=yes log-prefix="#DROP INVLD"
/ip firewall filter add action=return chain=chain-drop-invalid comment="Return from chain-drop-invalid"
/ip firewall filter add action=accept chain=forward comment="Accept Related or Established Connections (HIGH PRIORITY RULE)" connection-state=established,related
/ip firewall filter add action=accept chain=input comment="Allow mikrotik self-discovery" dst-address-type=broadcast dst-port=5678 protocol=udp
/ip firewall filter add action=accept chain=forward comment="Allow mikrotik neighbor-discovery" dst-address-type=broadcast dst-port=5678 protocol=udp
/ip firewall filter add action=jump chain=input comment="Allow router services on the lan" in-interface-list=list-router-input-services jump-target=chain-router-services-lan
/ip firewall filter add action=accept chain=chain-router-services-lan comment="DHCP clients to server" dst-port=67,68 protocol=udp
/ip firewall filter add action=accept chain=chain-router-services-lan comment="NTP clients to server" dst-port=123 protocol=udp
/ip firewall filter add action=accept chain=chain-router-services-lan comment="DNS clients to server" dst-port=53 protocol=udp
/ip firewall filter add action=accept chain=chain-router-services-lan comment="DNS clients to server" dst-port=53 protocol=tcp
/ip firewall filter add action=return chain=chain-router-services-lan comment="Return from chain-router-services-lan Chain"
/ip firewall filter add action=jump chain=input comment="Check for ping flooding" jump-target=chain-detect-icmp-flood protocol=icmp
/ip firewall filter add action=accept chain=chain-detect-icmp-flood comment="0:0 and limit for 5 pac/s Allow Ping" icmp-options=0:0-255 limit=5,5:packet protocol=icmp
/ip firewall filter add action=accept chain=chain-detect-icmp-flood comment="3:3 and limit for 5 pac/s Allow Traceroute" icmp-options=3:3 limit=5,5:packet protocol=icmp
/ip firewall filter add action=accept chain=chain-detect-icmp-flood comment="3:4 and limit for 5 pac/s Allow Path MTU Discovery" icmp-options=3:4 limit=5,5:packet protocol=icmp
/ip firewall filter add action=accept chain=chain-detect-icmp-flood comment="8:0 and limit for 5 pac/s Allow Ping" icmp-options=8:0-255 limit=5,5:packet protocol=icmp
/ip firewall filter add action=accept chain=chain-detect-icmp-flood comment="11:0 and limit for 5 pac/s Allow Traceroute" icmp-options=11:0-255 limit=5,5:packet protocol=icmp
/ip firewall filter add action=accept chain=chain-detect-icmp-flood comment="0:0 and limit for 50 pac/s Allow Ping tool speed-test" icmp-options=0:0-255 limit=50,5:packet protocol=icmp
/ip firewall filter add action=accept chain=chain-detect-icmp-flood comment="8:0 and limit for 50 pac/s Allow Ping tool speed-test" icmp-options=8:0-255 limit=50,5:packet protocol=icmp
/ip firewall filter add action=drop chain=chain-detect-icmp-flood comment="drop everything else" log=yes log-prefix="#DROP ICMP(flood)" protocol=icmp
/ip firewall filter add action=return chain=chain-detect-icmp-flood comment="Return from chain-detect-ping-flood Chain"
/ip firewall filter add action=passthrough chain=forward comment=DUMMY1 src-address-list=alist-fw-empty-dummy
/ip firewall filter add action=drop chain=input comment="Drop anyone in the Black List (Manually Added)" src-address-list=alist-fw-manual-block
/ip firewall filter add action=drop chain=forward comment="Drop anyone in the Black List (Manually Added)" src-address-list=alist-fw-manual-block
/ip firewall filter add action=drop chain=input comment="Drop anyone in the WAN Port Scanner List" src-address-list=alist-fw-port-scanner-ban
/ip firewall filter add action=drop chain=forward comment="Drop anyone in the WAN Port Scanner List" src-address-list=alist-fw-port-scanner-ban
/ip firewall filter add action=drop chain=input comment="Drop all Bogons" src-address-list=alist-fw-rfc-special
/ip firewall filter add action=drop chain=forward comment="Drop all Bogons" src-address-list=alist-fw-rfc-special
/ip firewall filter add action=passthrough chain=forward comment=DUMMY2 src-address-list=alist-fw-empty-dummy
/ip firewall filter add action=jump chain=forward comment=chain-containers-access connection-state=new in-interface-list=list-containers-outer jump-target=chain-containers-access out-interface=docker-infrastructure-br
/ip firewall filter add action=reject chain=chain-containers-access comment="Prevent outer containers access" in-interface-list=all reject-with=icmp-admin-prohibited
/ip firewall filter add action=return chain=chain-containers-access comment=chain-containers-access
/ip firewall filter add action=jump chain=input comment="Jump to RFC SSH Chain" dst-port=22,2223 jump-target=chain-ssh-staged-control protocol=tcp
/ip firewall filter add action=accept chain=chain-ssh-staged-control comment="Accept SSH allow-list" src-address-list=alist-fw-ssh-allow
/ip firewall filter add action=drop chain=chain-ssh-staged-control comment="Drop SSH ban-list" src-address-list=alist-fw-ssh-ban
/ip firewall filter add action=add-src-to-address-list address-list=alist-fw-ssh-ban address-list-timeout=1w3d chain=chain-ssh-staged-control comment="Transfer repeated attempts from SSH Stage 3 to Black-List" connection-state=new protocol=tcp src-address-list=alist-fw-ssh-stage3
/ip firewall filter add action=add-src-to-address-list address-list=alist-fw-ssh-stage3 address-list-timeout=3m chain=chain-ssh-staged-control comment="Add succesive attempts to SSH Stage 3" connection-state=new protocol=tcp src-address-list=alist-fw-ssh-stage2
/ip firewall filter add action=add-src-to-address-list address-list=alist-fw-ssh-stage2 address-list-timeout=40s chain=chain-ssh-staged-control comment="Add succesive attempts to SSH Stage 2" connection-state=new protocol=tcp src-address-list=alist-fw-ssh-stage1
/ip firewall filter add action=add-src-to-address-list address-list=alist-fw-ssh-stage1 address-list-timeout=5s chain=chain-ssh-staged-control comment="Add intial attempt to SSH Stage 1 List" connection-state=new protocol=tcp src-address-list=!alist-fw-ssh-allow
/ip firewall filter add action=accept chain=chain-ssh-staged-control comment="Accept remaining SSH"
/ip firewall filter add action=return chain=chain-ssh-staged-control comment="Return from chain-ssh-staged-control"
/ip firewall filter add action=passthrough chain=forward comment=DUMMY3 src-address-list=alist-fw-empty-dummy
/ip firewall filter add action=passthrough chain=forward comment=DUMMY4 src-address-list=alist-fw-empty-dummy
/ip firewall filter add action=jump chain=input comment="Jump to RFC Winbox Chain" dst-port=8291 jump-target=chain-winbox-staged-control protocol=tcp
/ip firewall filter add action=accept chain=chain-winbox-staged-control comment="Accept Winbox allow-list" src-address-list=alist-fw-winbox-allow
/ip firewall filter add action=drop chain=chain-winbox-staged-control comment="Drop Winbox ban-list" src-address-list=alist-fw-winbox-ban
/ip firewall filter add action=add-src-to-address-list address-list=alist-fw-winbox-ban address-list-timeout=1w3d chain=chain-winbox-staged-control comment="Transfer repeated attempts from Winbox Stage 3 to Black-List" connection-state=new protocol=tcp src-address-list=alist-fw-winbox-stage3
/ip firewall filter add action=add-src-to-address-list address-list=alist-fw-winbox-stage3 address-list-timeout=3m chain=chain-winbox-staged-control comment="Add succesive attempts to Winbox Stage 3" connection-state=new protocol=tcp src-address-list=alist-fw-winbox-stage2
/ip firewall filter add action=add-src-to-address-list address-list=alist-fw-winbox-stage2 address-list-timeout=40s chain=chain-winbox-staged-control comment="Add succesive attempts to Winbox Stage 2" connection-state=new protocol=tcp src-address-list=alist-fw-winbox-stage1
/ip firewall filter add action=add-src-to-address-list address-list=alist-fw-winbox-stage1 address-list-timeout=5s chain=chain-winbox-staged-control comment="Add Intial attempt to Winbox Stage 1" connection-state=new protocol=tcp src-address-list=!alist-fw-winbox-allow
/ip firewall filter add action=accept chain=chain-winbox-staged-control comment="Accept remaining Winbox"
/ip firewall filter add action=return chain=chain-winbox-staged-control comment="Return from chain-winbox-staged-control"
/ip firewall filter add action=passthrough chain=forward comment=DUMMY5 src-address-list=alist-fw-empty-dummy
/ip firewall filter add action=add-src-to-address-list address-list=alist-fw-port-scanner-ban address-list-timeout=10h chain=input comment="Add TCP Port Scanners to Address List" protocol=tcp psd=40,3s,2,1 src-address-list=!alist-fw-port-scanner-allow
/ip firewall filter add action=add-src-to-address-list address-list=alist-fw-port-scanner-ban address-list-timeout=10h chain=forward comment="Add TCP Port Scanners to Address List" protocol=tcp psd=40,3s,2,1 src-address-list=!alist-fw-port-scanner-allow
/ip firewall filter add action=passthrough chain=forward comment=DUMMY6 src-address-list=alist-fw-empty-dummy
/ip firewall filter add action=passthrough chain=forward comment=DUMMY7 src-address-list=alist-fw-empty-dummy
/ip firewall filter add action=accept chain=input comment="Accept Related or Established Connections" connection-state=established,related
/ip firewall filter add action=accept chain=forward comment="Accept New Connections" connection-state=new
/ip firewall filter add action=passthrough chain=forward comment=DUMMY8 src-address-list=alist-fw-empty-dummy
/ip firewall filter add action=drop chain=forward comment="WAN static-routes intruders not DSTNATed drop" connection-nat-state=dstnat connection-state=new in-interface="wan A" log=yes log-prefix="#DROP UNKNOWN (FWD/no DSTN)"
/ip firewall filter add action=drop chain=forward comment="Drop all other LAN Traffic" log=yes log-prefix="#DROP UNKNOWN (FWD)"
/ip firewall filter add action=jump chain=input comment=chain-awg-proxy-dns dst-port=53 jump-target=chain-awg-proxy-dns protocol=udp src-address-list=alist-awg-proxy
/ip firewall filter add action=accept chain=chain-awg-proxy-dns comment=chain-awg-proxy-dns-accept dst-port=53 protocol=udp src-address-list=alist-awg-proxy
/ip firewall filter add action=return chain=chain-awg-proxy-dns comment=chain-awg-proxy-dns
/ip firewall filter add action=jump chain=input comment="030 native WireGuard transport jump" dst-port=51820 jump-target=chain-awg-native-transport protocol=udp
/ip firewall filter add action=accept chain=chain-awg-native-transport comment="030 native WireGuard IPv4 transport accept" dst-port=51820 protocol=udp src-address-list=alist-fw-awg-transport
/ip firewall filter add action=return chain=chain-awg-native-transport comment="030 native WireGuard transport return"
/ip firewall filter add action=accept chain=input comment="Allow AWG IPv4 Transport" disabled=yes dst-port=51820 protocol=udp
/ip firewall filter add action=drop chain=input comment="Drop all other WAN Traffic" log=yes log-prefix="#DROP UNKNOWN (INPUT)"
/ip firewall nat add action=masquerade chain=srcnat comment="Masquerade Edge LAN WAN" out-interface-list=list-untrusted src-address=192.168.0.128/28
/ip firewall nat add action=masquerade chain=srcnat comment="Masquerade Edge Containers WAN" out-interface-list=list-untrusted src-address=172.16.16.128/26
/ip firewall nat add action=masquerade chain=srcnat comment="Masquerade Edge AWG Backend WAN" out-interface-list=list-untrusted src-address=172.17.1.0/30
/ip route add comment=GLOBAL disabled=no distance=1 dst-address=0.0.0.0/0 gateway=5.189.223.1 routing-table=main scope=30 target-scope=10
/ip route add blackhole comment="OSPF-LOCAL-AREA-blackhole anna" disabled=no distance=200 dst-address=192.168.90.0/24 routing-table=main scope=30 target-scope=10
/ip route add blackhole comment="OSPF-LOCAL-AREA-blackhole chr" disabled=no distance=200 dst-address=192.168.97.0/29 routing-table=main scope=30 target-scope=10
/ipv6 route add comment="IPv6 default via EdgeCenter gw" dst-address=::/0 gateway=2a11:27c0:105::1
/ipv6 address add address=2a11:27c0:105::981/48 advertise=no comment="EdgeCenter IPv6 (subnet ::980/125)" interface="wan A"
/ipv6 address add address=2a11:27c0:105:100::1 advertise=no comment="030 obfsc client VETH" interface=veth-awg-proxy-v6
/ipv6 firewall filter add action=jump chain=input comment=chain-ssh-staged-control dst-port=22,2223 jump-target=chain-ssh-staged-control protocol=tcp
/ipv6 firewall filter add action=accept chain=chain-ssh-staged-control comment="Accept SSH allow-list" src-address-list=alist-fw-ssh-allow
/ipv6 firewall filter add action=drop chain=chain-ssh-staged-control comment="Drop SSH ban-list" src-address-list=alist-fw-ssh-ban
/ipv6 firewall filter add action=add-src-to-address-list address-list=alist-fw-ssh-ban address-list-timeout=1w3d chain=chain-ssh-staged-control comment="Transfer repeated attempts from SSH Stage 3 to Black-List" connection-state=new protocol=tcp src-address-list=alist-fw-ssh-stage3
/ipv6 firewall filter add action=add-src-to-address-list address-list=alist-fw-ssh-stage3 address-list-timeout=3m chain=chain-ssh-staged-control comment="Add succesive attempts to SSH Stage 3" connection-state=new protocol=tcp src-address-list=alist-fw-ssh-stage2
/ipv6 firewall filter add action=add-src-to-address-list address-list=alist-fw-ssh-stage2 address-list-timeout=40s chain=chain-ssh-staged-control comment="Add succesive attempts to SSH Stage 2" connection-state=new protocol=tcp src-address-list=alist-fw-ssh-stage1
/ipv6 firewall filter add action=add-src-to-address-list address-list=alist-fw-ssh-stage1 address-list-timeout=5s chain=chain-ssh-staged-control comment="Add intial attempt to SSH Stage 1 List" connection-state=new protocol=tcp src-address-list=!alist-fw-ssh-allow
/ipv6 firewall filter add action=accept chain=chain-ssh-staged-control comment="Accept remaining SSH"
/ipv6 firewall filter add action=return chain=chain-ssh-staged-control comment="Return from chain-ssh-staged-control"
/ipv6 firewall filter add action=jump chain=input comment=chain-winbox-staged-control dst-port=8291 jump-target=chain-winbox-staged-control protocol=tcp
/ipv6 firewall filter add action=accept chain=chain-winbox-staged-control comment="Accept Winbox allow-list" src-address-list=alist-fw-winbox-allow
/ipv6 firewall filter add action=drop chain=chain-winbox-staged-control comment="Drop Winbox ban-list" src-address-list=alist-fw-winbox-ban
/ipv6 firewall filter add action=add-src-to-address-list address-list=alist-fw-winbox-ban address-list-timeout=1w3d chain=chain-winbox-staged-control comment="Transfer repeated attempts from Winbox Stage 3 to Black-List" connection-state=new protocol=tcp src-address-list=alist-fw-winbox-stage3
/ipv6 firewall filter add action=add-src-to-address-list address-list=alist-fw-winbox-stage3 address-list-timeout=3m chain=chain-winbox-staged-control comment="Add succesive attempts to Winbox Stage 3" connection-state=new protocol=tcp src-address-list=alist-fw-winbox-stage2
/ipv6 firewall filter add action=add-src-to-address-list address-list=alist-fw-winbox-stage2 address-list-timeout=40s chain=chain-winbox-staged-control comment="Add succesive attempts to Winbox Stage 2" connection-state=new protocol=tcp src-address-list=alist-fw-winbox-stage1
/ipv6 firewall filter add action=add-src-to-address-list address-list=alist-fw-winbox-stage1 address-list-timeout=5s chain=chain-winbox-staged-control comment="Add Intial attempt to Winbox Stage 1" connection-state=new protocol=tcp src-address-list=!alist-fw-winbox-allow
/ipv6 firewall filter add action=accept chain=chain-winbox-staged-control comment="Accept remaining Winbox"
/ipv6 firewall filter add action=return chain=chain-winbox-staged-control comment="Return from chain-winbox-staged-control"
/ipv6 firewall filter add action=accept chain=input comment="Allow ICMPv6 Input" protocol=icmpv6
/ipv6 firewall filter add action=accept chain=forward comment="Allow ICMPv6 Forward" protocol=icmpv6
/ipv6 firewall filter add action=accept chain=input comment="Allow AWG IPv6 Transport" disabled=yes dst-port=51820 protocol=udp
/ipv6 firewall filter add action=accept chain=input comment="Accept Established Related IPv6" connection-state=established,related
/ipv6 firewall filter add action=drop chain=input comment="Drop Other IPv6 Input"
/ipv6 firewall filter add action=drop chain=forward comment="Drop Other IPv6 Forward"
/ppp secret add comment="used by \$SECRET" name=TELEGRAM_TOKEN profile=null service=async
/ppp secret add comment="used by \$SECRET" name=TELEGRAM_CHAT_ID profile=null service=async
/ppp secret add comment="used by \$SECRET" name=SSH_PASSWORD profile=null service=async
/ppp secret add comment="used by \$SECRET" name=SSH_PORT profile=null service=async
/ppp secret add comment="used by \$SECRET" name=SSH_USER profile=null service=async
/ppp secret add comment="used by \$SECRET" name=SSH_SERVER profile=null service=async
/ppp secret add comment="used by \$SECRET" name=BACKUP_PASSWORD profile=null service=async
/ppp secret add comment="used by \$SECRET" name=BANDWIDTH_TEST_USER profile=null service=async
/ppp secret add comment="used by \$SECRET" name=BANDWIDTH_TEST_PASSWORD profile=null service=async
/ppp secret add comment="used by \$SECRET" name=SSH_KNOCK_SOURCE_IP profile=null service=async
/routing filter rule add chain=ospf-in comment=DISCARDED-GLOBAL rule="if (protocol ospf && dst-len==0) { set comment DISCARDED-GLOBAL; reject; }"
/routing filter rule add chain=ospf-in comment=OSPF-INTER-AREA-ACC disabled=no rule="if (protocol ospf && ospf-type inter) { set comment OSPF-LOCAL-AREA; accept; }"
/routing filter rule add chain=ospf-in comment=OSPF-INTRA-AREA-ACC disabled=no rule="if (protocol ospf && ospf-type intra) { set comment OSPF-LOCAL-AREA; accept; }"
/routing filter rule add chain=ospf-in comment="comment other OSPF" disabled=no rule="if ( protocol ospf) { set comment PENDING; }"
/routing filter rule add chain=ospf-out-accept-all comment=OSPF-LOCAL-AREA disabled=no rule="if (protocol ospf) { set comment OSPF-LOCAL-AREA; accept; }"
/routing id add comment="OSPF-ID for main routing table" id=10.255.255.130 name=edge-main-10.255.255.130
/routing ospf instance add comment="OSPF Common - inject into \"main\" table" disabled=no in-filter-chain=ospf-in name=routes-inject-into-main originate-default=never out-filter-chain=ospf-out-accept-all router-id=edge-main-10.255.255.130 routing-table=main version=2 vrf=main
/routing ospf area add area-id=0.0.0.0 comment="030 OSPF native overlay" instance=routes-inject-into-main name=backbone type=default
/routing ospf interface-template add area=backbone comment="030 OSPF native overlay" disabled=no interfaces=wg-unified priority=255 type=nbma
/routing ospf interface-template add area=backbone comment="OSPF native LAN announcement" disabled=no networks=192.168.0.128/28 priority=255
/routing ospf static-neighbor add address=10.10.10.140%wg-unified area=backbone comment="030 OSPF anna"
/routing ospf static-neighbor add address=10.10.10.190%wg-unified area=backbone comment="030 OSPF chr"
/system clock set time-zone-name=Europe/Moscow
/system identity set name=edge
/system ntp client set enabled=yes
/system ntp client servers add address=de.pool.ntp.org
/system ntp client servers add address=ptbtime2.ptb.de
/system script add dont-require-permissions=yes name=doEnvironmentClearance owner=automation policy=ftp,reboot,read,write,policy,test,password,sensitive,romon source="# clear all global variables (called before doEnvironmentSetup, so no guard here)\r\
    \n/system script environment remove [find]\r\
    \n\r\
    \n"
/system script add dont-require-permissions=yes name=doEnvironmentSetup owner=automation policy=ftp,reboot,read,write,policy,test,password,sensitive,romon source="# Example call\
    \n# \$globalNoteMe value=\"12345\"\
    \n# \$globalNoteMe value=\"progress\" verbose=true\
    \n# outputs \$value using both :put and :log info\
    \n# verbose=true is skipped unless :global globalUseVerboseLog is true (quiet markers stay always-on)\
    \n:global globalUseVerboseLog\
    \n:if (!any \$globalUseVerboseLog) do={ :set globalUseVerboseLog false }\
    \n\
    \n:global globalNoteMe\
    \n:if (!any \$globalNoteMe) do={\
    \n    :global globalNoteMe do={\
    \n\
    \n        :global globalUseVerboseLog\
    \n        :if (\$verbose = true) do={\
    \n            :if (!\$globalUseVerboseLog) do={ :return \"\" }\
    \n        }\
    \n\
    \n        :local scriptname [:jobname]\
    \n        :local state \"\$scriptname: \$value\"\
    \n        :put \"\$state\"\
    \n        :log info \"\$state\"\
    \n\
    \n    }\
    \n}\
    \n\
    \n# Example call\
    \n# \$globalScriptBeforeRun \$scriptname\
    \n# \$globalScriptBeforeRun \$scriptname \"NETWATCH\"\
    \n# prevents second instance of the same script and logs the start; \$2 is an optional context postfix\
    \n:global globalScriptBeforeRun\
    \n:if (!any \$globalScriptBeforeRun) do={\
    \n    :global globalScriptBeforeRun do={\
    \n\
    \n        :global globalNoteMe\
    \n        :if ([:len \$1] > 0) do={\
    \n\
    \n            :local scriptname [:jobname]\
    \n            :local context \"\"\
    \n            :if ([:len \$2] > 0) do={ :set context \" (\$2 context)\" }\
    \n\
    \n            :local state \"\$scriptname instance already running - prevent new instance\$context\"\
    \n            :if ([/system script job print count-only as-value where script=\$scriptname] > 1) do={\
    \n                :log error \$state\
    \n                \$globalNoteMe value=\$state\
    \n                :error \$state\
    \n            }\
    \n\
    \n            :set state \"Starting script: \$scriptname\$context\"\
    \n            \$globalNoteMe value=\$state\
    \n\
    \n        }\
    \n    }\
    \n}\
    \n\
    \n# Example call\
    \n# \$globalSafeScriptCall \"doImperialMarch\" \"STARTUP\"\
    \n# runs a script if it exists, never throws; \$2 is an optional context postfix\
    \n# uses :log directly - it may be called before globalNoteMe exists\
    \n:global globalSafeScriptCall\
    \n:if (!any \$globalSafeScriptCall) do={\
    \n    :global globalSafeScriptCall do={\
    \n\
    \n        :local targetScript [:tostr \$1]\
    \n        :local context \"\"\
    \n        :if ([:len \$2] > 0) do={ :set context \" (\$2 context)\" }\
    \n        :local itsOk false\
    \n\
    \n        :if ([:len \$targetScript] = 0) do={ :return \$itsOk }\
    \n\
    \n        :if ([:len [/system script find name=\$targetScript]] = 0) do={\
    \n            :log warning \"Script not found: \$targetScript\$context\"\
    \n            :put \"Script not found: \$targetScript\$context\"\
    \n            :return \$itsOk\
    \n        }\
    \n\
    \n        :onerror errorDescr in={\
    \n            :log warning \"Starting script: \$targetScript\$context\"\
    \n            :put \"Starting script: \$targetScript\$context\"\
    \n            /system script run \$targetScript\
    \n            :set itsOk true\
    \n        } do={\
    \n            :log error \"FAIL Starting script: \$targetScript\$context: \$errorDescr\"\
    \n            :put \"FAIL Starting script: \$targetScript\$context\"\
    \n        }\
    \n\
    \n        :return \$itsOk\
    \n    }\
    \n}\
    \n\
    \n# Example call\
    \n# \$globalSecret\
    \n# \$globalSecret get <name>\
    \n# \$globalSecret set <name> password=<password>\
    \n# \$globalSecret remove <name>\
    \n# \$globalSecret print\
    \n# stored entries are marked in /ppp secret with comment \"used by \$SECRET\" - this marker is data on devices, do not rename\
    \n:global globalSecret\
    \n:if (!any \$globalSecret) do={\
    \n    :global globalSecret do={\
    \n\
    \n        :global globalSecret\
    \n\
    \n        # helpers\
    \n        :local fixprofile do={\
    \n            :if ([/ppp profile find name=\"null\"]) do={ :put \"nothing\" } else={\
    \n                /ppp profile add bridge-learning=no change-tcp-mss=no local-address=0.0.0.0 name=\"null\" only-one=yes remote-address=0.0.0.0 session-timeout=1s use-compression=no use-encryption=no use-mpls=no use-upnp=no\
    \n            }\
    \n        }\
    \n\
    \n        :local lppp [:len [/ppp secret find where name=\$2]]\
    \n\
    \n        :local checkexist do={\
    \n            :if (\$lppp = 0) do={\
    \n                :error \"\\\$globalSecret: cannot find \$2 in secret store\"\
    \n            }\
    \n        }\
    \n\
    \n        # \$globalSecret\
    \n        :if ([:typeof \$1] != \"str\") do={\
    \n            :put \"\\\$globalSecret\"\
    \n            :put \"   uses /ppp/secrets to store stuff like REST apikeys, or other sensitive data\"\
    \n            :put \"\\t\\\$globalSecret print - prints stored secret passwords\"\
    \n            :put \"\\t\\\$globalSecret get <name> - gets a stored secret\"\
    \n            :put \"\\t\\\$globalSecret set <name> password=\\\"YOUR_SECRET\\\" - sets a secret password\"\
    \n            :put \"\\t\\\$globalSecret remove <name> - removes a secret\"\
    \n            :return\
    \n        }\
    \n\
    \n        # \$globalSecret print\
    \n        :if (\$1~\"^pr\") do={\
    \n            /ppp secret print where comment~\"\\\\\\\$SECRET\"\
    \n            :return\
    \n        }\
    \n\
    \n        # \$globalSecret get\
    \n        :if (\$1~\"get\") do={\
    \n            \$checkexist\
    \n            :local sid [/ppp secret find where name=\$2]\
    \n            :if ([:len \$sid] = 0) do={ :error \"\\\$globalSecret: cannot find \$2 in secret store\" }\
    \n            :return [/ppp secret get \$sid password]\
    \n        }\
    \n\
    \n        # \$globalSecret set\
    \n        :if (\$1~\"set|add\") do={\
    \n            :if ([:typeof \$password] = \"str\") do={} else={ :error \"\\\$globalSecret: password= required\" }\
    \n            :if (\$lppp = 0) do={\
    \n                /ppp secret add name=\$2 password=\$password\
    \n            } else={\
    \n                /ppp secret set [/ppp secret find where name=\$2] password=\$password\
    \n            }\
    \n            \$fixprofile\
    \n            /ppp secret set [/ppp secret find where name=\$2] comment=\"used by \\\$SECRET\"\
    \n            /ppp secret set [/ppp secret find where name=\$2] profile=\"null\"\
    \n            /ppp secret set [/ppp secret find where name=\$2] service=\"async\"\
    \n            :return [\$globalSecret get \$2]\
    \n        }\
    \n\
    \n        # \$globalSecret remove\
    \n        :if (\$1~\"rm|rem|del\") do={\
    \n            \$checkexist\
    \n            :return [/ppp secret remove [/ppp secret find where name=\$2]]\
    \n        }\
    \n\
    \n        :error \"\\\$globalSecret: bad command\"\
    \n    }\
    \n}\
    \n\
    \n# Example call\
    \n# \$globalTgMessage value=\"text\"\
    \n:global globalTgMessage\
    \n:if (!any \$globalTgMessage) do={\
    \n    :global globalTgMessage do={\
    \n\
    \n        :global globalNoteMe\
    \n        :global globalSecret\
    \n        :global globalTimestamp\
    \n\
    \n        :local tToken \"\$[\$globalSecret get TELEGRAM_TOKEN]\"\
    \n        :local tGroupId \"\$[\$globalSecret get TELEGRAM_CHAT_ID]\"\
    \n        :local tUrl \"https://relay.usetheforce.io/bot\$tToken/sendMessage\\\?chat_id=\$tGroupId\"\
    \n\
    \n        :local sysname (\"#\" . [/system identity get name])\
    \n        :local scriptname [:jobname]\
    \n\
    \n        :local tgMessage (\"\$scriptname %C2%A9%EF%B8%8F \$sysname: \$value\")\
    \n\
    \n        :local state \"Sending telegram message... \$tgMessage\"\
    \n        \$globalNoteMe value=\$tgMessage\
    \n\
    \n        :onerror errorDescr in={\
    \n            :local logName (\"RAM/\" . [\$globalTimestamp] . \"-\" . [:rndstr length=6 from=\"HtsP2n8qZ\"] . \".telegram.log.txt\")\
    \n            :local fetchCmd \"/tool fetch http-method=post mode=https url=\\\"\$tUrl\\\" http-data=\\\"text=\$tgMessage\\\" keep-result=no\"\
    \n\
    \n            /file remove [find where name=\$logName]\
    \n            :local jobId [:execute file=\$logName script=\$fetchCmd]\
    \n            :local ticks 0\
    \n            :local timedOut false\
    \n\
    \n            :while (([:len [/system script job find where .id=\$jobId]] = 1) && (\$ticks < 30)) do={\
    \n                :set ticks (\$ticks + 1)\
    \n                :delay 1s\
    \n            }\
    \n\
    \n            :if ([:len [/system script job find where .id=\$jobId]] = 1) do={\
    \n                /system script job remove \$jobId\
    \n                :set timedOut true\
    \n            }\
    \n\
    \n            :local protocol \"\"\
    \n            :local logFile [/file find where name=\$logName]\
    \n            :if ([:len \$logFile] = 1) do={\
    \n                :set protocol [/file get \$logFile contents]\
    \n                /file remove \$logFile\
    \n            }\
    \n\
    \n            :if (\$timedOut) do={\
    \n                :error \"Telegram fetch timed out after 30s: \$protocol\"\
    \n            }\
    \n\
    \n            :if (!(\$protocol ~ \"status: finished\")) do={\
    \n                :error \"Telegram fetch failed: \$protocol\"\
    \n            }\
    \n        } do={\
    \n            :set state \"Telegram notify error: \$errorDescr\"\
    \n            \$globalNoteMe value=\$state\
    \n        }\
    \n    }\
    \n}\
    \n\
    \n# Example call\
    \n# \$globalIPSECPolicyUpdateViaSSH 1.2.3.4\
    \n:global globalIPSECPolicyUpdateViaSSH\
    \n:if (!any \$globalIPSECPolicyUpdateViaSSH) do={\
    \n    :global globalIPSECPolicyUpdateViaSSH do={\
    \n\
    \n        :global globalRemoteIp\
    \n        :global globalNoteMe\
    \n\
    \n        :if ([:len \$1] > 0) do={\
    \n            :global globalRemoteIp (\"\$1\" . \"/32\")\
    \n        }\
    \n\
    \n        :if (!any \$globalRemoteIp) do={\
    \n            :global globalRemoteIp \"0.0.0.0/32\"\
    \n        }\
    \n\
    \n        :local state \"RPC... \$value\"\
    \n        \$globalNoteMe value=\$state\
    \n        :local count [:len [/system script find name=\"doUpdatePoliciesRemotely\"]]\
    \n        :if (\$count > 0) do={\
    \n            :set state \"Starting policies process... \$globalRemoteIp\"\
    \n            \$globalNoteMe value=\$state\
    \n            /system script run doUpdatePoliciesRemotely\
    \n        }\
    \n    }\
    \n}\
    \n\
    \n# Example call\
    \n# \$globalNewNetworkMember ip=192.168.90.130 mac=50:DE:06:25:C2:FC gip=192.168.98.130 comm=iPadAlxPro ssid=\"WiFi 5\"\
    \n:global globalNewNetworkMember\
    \n:if (!any \$globalNewNetworkMember) do={\
    \n    :global globalNewNetworkMember do={\
    \n\
    \n        :global globalNoteMe\
    \n\
    \n        # to prevent connection\
    \n        :local guestDhcp \"guest-dhcp-server\"\
    \n\
    \n        # to allow connection\
    \n        :local mainDhcp \"main-dhcp-server\"\
    \n\
    \n        # when DHCP not using (add arp for leases)\
    \n        :local arpInterface \"main-infrastructure-br\"\
    \n        :local state \"Adding new network member... \"\
    \n        \$globalNoteMe value=\$state\
    \n\
    \n        # incoming named params\
    \n        :local newIp [:tostr \$ip]\
    \n        :local newBlockedIp [:tostr \$gip]\
    \n        :local newMac [:tostr \$mac]\
    \n        :local comment [:tostr \$comm]\
    \n        :local newSsid [:tostr \$ssid]\
    \n        :if ([:len \$newIp] > 0) do={\
    \n            :if ([:typeof [:toip \$newIp]] != \"ip\") do={\
    \n                :set state \"Error: bad IP parameter passed - (\$newIp)\"\
    \n                \$globalNoteMe value=\$state\
    \n                :return false\
    \n            }\
    \n        } else={\
    \n            :set state \"Error: bad IP parameter passed - (\$newIp)\"\
    \n            \$globalNoteMe value=\$state\
    \n            :return false\
    \n        }\
    \n\
    \n        :onerror errorDescr in={\
    \n\
    \n            :set state \"Removing existing DHCP configuration for (\$newIp/\$newMac) on \$mainDhcp\"\
    \n            \$globalNoteMe value=\$state\
    \n            /ip dhcp-server lease remove [find address=\$newIp]\
    \n            /ip dhcp-server lease remove [find mac-address=\$newMac]\
    \n\
    \n            :set state \"Adding DHCP configuration for (\$newIp/\$newMac) on \$mainDhcp\"\
    \n            \$globalNoteMe value=\$state\
    \n\
    \n            :if ([:len [/ip dhcp-server find where name=\"\$mainDhcp\"]] > 0) do={\
    \n                /ip dhcp-server lease add address=\$newIp mac-address=\$newMac server=\$mainDhcp comment=\$comment\
    \n                \$globalNoteMe value=\"Done\"\
    \n            } else={\
    \n                :set state \"Cant find DHCP server \$mainDhcp. SKIPPED.\"\
    \n                \$globalNoteMe value=\$state\
    \n            }\
    \n\
    \n        } do={\
    \n            :set state \"Error: something fail on DHCP configuration 'allow' step for (\$newIp/\$newMac) on \$mainDhcp: \$errorDescr\"\
    \n            \$globalNoteMe value=\$state\
    \n            :return false\
    \n        }\
    \n\
    \n        :onerror errorDescr in={\
    \n\
    \n            /ip dhcp-server lease remove [find address=\$newBlockedIp]\
    \n            :set state \"Adding DHCP configuration for (\$newBlockedIp/\$newMac) on \$guestDhcp (preventing connections to guest network)\"\
    \n            \$globalNoteMe value=\$state\
    \n\
    \n            :if ([:len [/ip dhcp-server find where name=\"\$guestDhcp\"]] > 0) do={\
    \n                /ip dhcp-server lease add address=\$newBlockedIp block-access=yes mac-address=\$newMac server=\$guestDhcp comment=(\$comment . \"(blocked)\")\
    \n                \$globalNoteMe value=\"Done\"\
    \n            } else={\
    \n                :set state \"Cant find DHCP server \$guestDhcp. SKIPPED.\"\
    \n                \$globalNoteMe value=\$state\
    \n            }\
    \n\
    \n        } do={\
    \n            :set state \"Error: something fail on DHCP configuration 'block' step for (\$newBlockedIp/\$newMac) on \$guestDhcp: \$errorDescr\"\
    \n            \$globalNoteMe value=\$state\
    \n            :return false\
    \n        }\
    \n\
    \n        :onerror errorDescr in={\
    \n\
    \n            :set state \"Adding ARP static entries for (\$newBlockedIp/\$newMac) on \$mainDhcp\"\
    \n            \$globalNoteMe value=\$state\
    \n            /ip arp remove [find address=\$newIp]\
    \n            /ip arp remove [find address=\$newBlockedIp]\
    \n            /ip arp remove [find mac-address=\$newMac]\
    \n\
    \n            :if ([:len [/interface find where name=\"\$arpInterface\"]] > 0) do={\
    \n                /ip arp add address=\$newIp interface=\$arpInterface mac-address=\$newMac comment=\$comment\
    \n                \$globalNoteMe value=\"Done\"\
    \n            } else={\
    \n                :set state \"Cant find interface \$arpInterface. SKIPPED.\"\
    \n                \$globalNoteMe value=\$state\
    \n            }\
    \n\
    \n        } do={\
    \n            :set state \"Error: something fail on ARP configuration step: \$errorDescr\"\
    \n            \$globalNoteMe value=\$state\
    \n            :return false\
    \n        }\
    \n\
    \n        :onerror errorDescr in={\
    \n\
    \n            :set state \"Adding CAPs ACL static entries for (\$newBlockedIp/\$newMac) on \$newSsid\"\
    \n            \$globalNoteMe value=\$state\
    \n\
    \n            # avoid parse errors using Execute when no wireless package installed\
    \n            :if ([:len [/system package find where name=\"wireless\" and disabled=no]] > 0) do={\
    \n                :local asyncCmd \"/caps-man access-list remove [find mac-address=\$newMac];\"\
    \n                :local jobid [:execute script=\$asyncCmd]\
    \n\
    \n                :set asyncCmd \"/caps-man access-list add action=accept allow-signal-out-of-range=10s client-to-client-forwarding=yes comment=\\\"\$comment\\\" disabled=no mac-address=\$newMac ssid-regexp=\\\"\$newSsid\\\" place-before=1;\"\
    \n                :set jobid [:execute script=\$asyncCmd]\
    \n            }\
    \n\
    \n        } do={\
    \n            :set state \"Error: something fail on CAPS configuration step: \$errorDescr\"\
    \n            \$globalNoteMe value=\$state\
    \n            :return false\
    \n        }\
    \n\
    \n        :return true\
    \n\
    \n    }\
    \n}\
    \n\
    \n# Example call\
    \n# \$globalNewClientCert argClients=\"anna.ipsec, mikrouter.ipsec\" argUsage=\"tls-client,digital-signature,key-encipherment\"\
    \n# \$globalNewClientCert argClients=\"anna.capsman, mikrouter.capsman\" argUsage=\"digital-signature,key-encipherment\"\
    \n# \$globalNewClientCert argClients=\"anna.proxy\" argUsage=\"tls-server,digital-signature,key-encipherment\" addSAN=\"*.anna.home\"\
    \n# \$globalNewClientCert argClients=\"185.13.148.14\" argUsage=\"tls-server\" argBindAsIP=\"any\"\
    \n:global globalNewClientCert\
    \n:if (!any \$globalNewClientCert) do={\
    \n    :global globalNewClientCert do={\
    \n\
    \n        # generates IPSEC certs CLIENT TEMPLATE, then requests SCEP to sign it\
    \n        # This script is a SCEP-client, it request the server to provide a new certificate\
    \n        # it ONLY form the request via API to remote SCEP server\
    \n\
    \n        # incoming named params\
    \n        :local clients [:tostr \$argClients]\
    \n        :local prefs [:tostr \$argUsage]\
    \n        :local asIp \$argBindAsIP\
    \n        :local san \$addSAN\
    \n\
    \n        # scope global functions\
    \n        :global globalNoteMe\
    \n        :global globalSecret\
    \n\
    \n        :local state \"\"\
    \n\
    \n        :if ([:len \$clients] > 0) do={\
    \n            :if ([:typeof [:tostr \$clients]] != \"str\") do={\
    \n                :set state \"Error: bad 'clients' parameter passed - (\$clients)\"\
    \n                \$globalNoteMe value=\$state\
    \n                :return false\
    \n            }\
    \n        } else={\
    \n            :set state \"Error: bad 'clients' parameter passed - (\$clients)\"\
    \n            \$globalNoteMe value=\$state\
    \n            :return false\
    \n        }\
    \n\
    \n        :onerror errorDescr in={\
    \n\
    \n            # clients\
    \n            :local ids [:toarray \"\$clients\"]\
    \n            :local fakeDomain \"myvpn.fake.org\"\
    \n            :local scepAlias \"CHR\"\
    \n            :set state \"Started requests generation\"\
    \n            \$globalNoteMe value=\$state\
    \n\
    \n            # this fields should be empty IPSEC/ike2/RSA to work, i can't get it functional with filled fields\
    \n            :local country \"RU\"\
    \n            :local certState \"MSC\"\
    \n            :local locality \"Moscow\"\
    \n            :local organization \"IKEv2 Home\"\
    \n            :local unit \"IKEv2 Mikrotik\"\
    \n\
    \n            :local keySize \"2048\"\
    \n\
    \n            :local scepUrl \"http://185.13.148.14/scep/grant\"\
    \n\
    \n            :local tname \"\"\
    \n            :foreach userName in=\$ids do={\
    \n\
    \n                :if ([:typeof \$san] != \"str\") do={\
    \n                    :set san \$userName\
    \n                }\
    \n\
    \n                # create a client certificate (that will be just a template while not signed)\
    \n                :if ([:len \$asIp] > 0) do={\
    \n\
    \n                    :set state \"CLIENT TEMPLATE certificates generation as IP...  \$userName\"\
    \n                    \$globalNoteMe value=\$state\
    \n\
    \n                    :set tname \"S.\$userName@\$scepAlias\"\
    \n\
    \n                    :if ([:len [/certificate find where name=\"\$tname\"]] > 0) do={\
    \n                        :set state \"Error: found certificate named (\$tname) -  cannot create the same one\"\
    \n                        \$globalNoteMe value=\$state\
    \n                        :return false\
    \n                    } else={\
    \n                        /certificate add name=\"\$tname\" common-name=\"\$userName@\$scepAlias\" subject-alt-name=\"IP:\$userName,DNS:\$fakeDomain\" key-usage=\$prefs country=\"\$country\" state=\"\$certState\" locality=\"\$locality\" organization=\"\$organization\" unit=\"\$unit\" key-size=\"\$keySize\" days-valid=365\
    \n                    }\
    \n\
    \n                } else={\
    \n\
    \n                    :set state \"CLIENT TEMPLATE certificates generation as EMAIL...  \$userName\"\
    \n                    \$globalNoteMe value=\$state\
    \n\
    \n                    :set tname \"C.\$userName@\$scepAlias\"\
    \n\
    \n                    :if ([:len [/certificate find where name=\"\$tname\"]] > 0) do={\
    \n                        :set state \"Error: found certificate named (\$tname) -  cannot create the same one\"\
    \n                        \$globalNoteMe value=\$state\
    \n                        :return false\
    \n                    } else={\
    \n                        /certificate add name=\"\$tname\" common-name=\"\$userName@\$scepAlias\" subject-alt-name=\"email:\$userName@\$fakeDomain,DNS:\$san\" key-usage=\$prefs country=\"\$country\" state=\"\$certState\" locality=\"\$locality\" organization=\"\$organization\" unit=\"\$unit\" key-size=\"\$keySize\" days-valid=365\
    \n                    }\
    \n\
    \n                }\
    \n\
    \n                :set state \"Pushing sign request...\"\
    \n                \$globalNoteMe value=\$state\
    \n                /certificate add-scep template=\"\$tname\" scep-url=\"\$scepUrl\"\
    \n\
    \n                :delay 6s\
    \n\
    \n                # we now have to wait while on remote [mikrotik] this request will be granted and pushed back ready-to-use certificate\
    \n                :set state \"We now have to wait while on remote [mikrotik] this request will be granted and pushed back ready-to-use certificate... \"\
    \n                \$globalNoteMe value=\$state\
    \n\
    \n                :set state \"Proceed to remote SCEP please, find this request and approve it. I'll wait 30 seconds\"\
    \n                \$globalNoteMe value=\$state\
    \n\
    \n                :delay 30s\
    \n\
    \n                :local baseLength 5\
    \n                :for j from=1 to=\$baseLength do={\
    \n                    :if ([:len [/certificate find where status=\"idle\" name=\"\$tname\"]] > 0) do={\
    \n\
    \n                        :set state \"Got it at last. Exporting to file\"\
    \n                        \$globalNoteMe value=\$state\
    \n\
    \n                        /certificate set trusted=yes [find where name=\"\$tname\" and status=\"idle\"]\
    \n\
    \n                        # export the CA, client certificate, and private key\
    \n                        # Configure CERTIFICATE_EXPORT_PASSPHRASE in \$globalSecret before requesting export.\
    \n                        /certificate export-certificate [find where name=\"\$tname\" and status=\"idle\"] export-passphrase=\"\$[\$globalSecret get CERTIFICATE_EXPORT_PASSPHRASE]\" type=pkcs12\
    \n\
    \n                        :return true\
    \n\
    \n                    } else={\
    \n\
    \n                        :set state \"Waiting for mikrotik to download the certificate...\"\
    \n                        \$globalNoteMe value=\$state\
    \n                        :delay 8s\
    \n\
    \n                    }\
    \n                }\
    \n            }\
    \n\
    \n            :return false\
    \n\
    \n        } do={\
    \n            :set state \"Error: something fail on SCEP certificates issuing step: \$errorDescr\"\
    \n            \$globalNoteMe value=\$state\
    \n            :return false\
    \n        }\
    \n    }\
    \n}\
    \n\
    \n# Example call\
    \n# :put [\$globalTimestamp]\
    \n# returns \"yyyyMMdd-HHmmss\" for both old and new RouterOS date formats\
    \n:global globalTimestamp\
    \n:if (!any \$globalTimestamp) do={\
    \n    :global globalTimestamp do={\
    \n        /system clock\
    \n        :local vdate [get date]\
    \n        :local vtime [get time]\
    \n        :local vdoff [:toarray \"0,4,5,7,8,10\"]\
    \n        :local mon2 [:pick \$vdate (\$vdoff->2) (\$vdoff->3)]\
    \n        :local mon [:tonum \$mon2]\
    \n        :if (\$vdate ~ \".../../....\") do={\
    \n            :set vdoff [:toarray \"7,11,1,3,4,6\"]\
    \n            :set mon ([:find \"xxanebarprayunulugepctovecANEBARPRAYUNULUGEPCTOVEC\" [:pick \$vdate (\$vdoff->2) (\$vdoff->3)] -1] / 2)\
    \n            :if (\$mon > 12) do={ :set mon (\$mon - 12) }\
    \n            :set mon2 [:pick (100 + \$mon) 1 3]\
    \n        }\
    \n        :local yyyy [:pick \$vdate (\$vdoff->0) (\$vdoff->1)]\
    \n        :local dd [:pick \$vdate (\$vdoff->4) (\$vdoff->5)]\
    \n        :local hh [:pick \$vtime 0 2]\
    \n        :local mm [:pick \$vtime 3 5]\
    \n        :local ss [:pick \$vtime 6 8]\
    \n\
    \n        :return \"\$yyyy\$mon2\$dd-\$hh\$mm\$ss\"\
    \n    }\
    \n}\
    \n\
    \n# Example call\
    \n# \$globalCallFetch \"/tool fetch url=sftp://host:port/dst src-path=file user=u password=p upload=yes\"\
    \n# calls Fetch as a background job and reports its output\
    \n:global globalCallFetch\
    \n:if (!any \$globalCallFetch) do={\
    \n    :global globalCallFetch do={\
    \n\
    \n        :global globalNoteMe\
    \n        :global globalTimestamp\
    \n        :global globalFetchWaitTicks\
    \n\
    \n        :if ([:len \$1] > 0) do={\
    \n\
    \n            :local asyncCmd \"\$1\"\
    \n\
    \n            :local state \"I'm now putting: \$asyncCmd\"\
    \n            \$globalNoteMe value=\$state verbose=true\
    \n\
    \n            :local stamp [\$globalTimestamp]\
    \n\
    \n            :local salt [:rndstr length=6 from=\"HtsP2n8qZ\"]\
    \n            :local logName \"RAM/\$stamp-\$salt.log.txt\"\
    \n\
    \n            /file remove [find where name=\"\$logName\"]\
    \n\
    \n            :local jobid [:execute file=\$logName script=\$asyncCmd]\
    \n\
    \n            :set state \"Waiting the end of process for protocol \$logName to be ready, max 30 seconds...\"\
    \n            \$globalNoteMe value=\$state verbose=true\
    \n\
    \n            :set globalFetchWaitTicks 0\
    \n            :while (([:len [/system script job find where .id=\$jobid]] = 1) && (\$globalFetchWaitTicks < 30)) do={\
    \n                :set globalFetchWaitTicks (\$globalFetchWaitTicks + 1)\
    \n                :delay 1s\
    \n\
    \n                :set state \"waiting fetch result... \$globalFetchWaitTicks\"\
    \n                \$globalNoteMe value=\$state verbose=true\
    \n            }\
    \n\
    \n            :set state \"Done. Elapsed Seconds: \$globalFetchWaitTicks\\r\\n\"\
    \n            \$globalNoteMe value=\$state verbose=true\
    \n\
    \n            :if ([:len [/file find where name=\"\$logName\"]] = 1) do={\
    \n\
    \n                :local filecontent [/file get [/file find where name=\"\$logName\"] contents]\
    \n                :set state \"Result of Fetch:\\r\\n****************************\\r\\n\$filecontent\\r\\n****************************\"\
    \n                \$globalNoteMe value=\$state verbose=true\
    \n\
    \n                /file remove [find where name=\"\$logName\"]\
    \n\
    \n            } else={\
    \n\
    \n                :set state \"Result of Fetch:\\r\\n****************************\\r\\n 30Sec Timeout exceeded - still no log file \\r\\n****************************\"\
    \n                \$globalNoteMe value=\$state verbose=true\
    \n\
    \n            }\
    \n        }\
    \n    }\
    \n}\
    \n\
    \n# Example call\
    \n# :local errorDef [\$globalCallSftp \"RAM/scripts/doBackup.rsc.txt\" \"REPO/raw/src/scripts/doBackup.rsc.txt\"]\
    \n# \$1=src \$2=dst (positional \E2\80\94 named src=/dst= empty inside :global do= on field 7.x)\
    \n# operation - returns \"\" on success, error text otherwise\
    \n# prefix sftp-session-cut: caller stops the remaining uploads\
    \n:global globalCallSftp\
    \n:if (!any \$globalCallSftp) do={\
    \n    :global globalCallSftp do={\
    \n\
    \n        :global globalNoteMe\
    \n        :global globalSecret\
    \n        :global globalTimestamp\
    \n\
    \n        :local src [:tostr \$1]\
    \n        :local dst [:tostr \$2]\
    \n\
    \n        :if (([:len \$src] = 0) or ([:len \$dst] = 0)) do={\
    \n            :return \"sftp: src and dst are required\"\
    \n        }\
    \n\
    \n        :local ftpServer \"\$[\$globalSecret get SSH_SERVER]\"\
    \n        :local ftpPort \"\$[\$globalSecret get SSH_PORT]\"\
    \n        :local ftpUser \"\$[\$globalSecret get SSH_USER]\"\
    \n        :local ftpPass \"\$[\$globalSecret get SSH_PASSWORD]\"\
    \n        :local logName (\"RAM/\" . [\$globalTimestamp] . \"-\" . [:rndstr length=6 from=\"HtsP2n8qZ\"] . \".log.txt\")\
    \n        # no \\\" inside \"...\" \E2\80\94 RouterOS ends the string at the inner quote\
    \n        # 90s: ~1MB WAN upload can exceed the old 30s idle/parent wait\
    \n        :local fetchCmd \"/tool fetch mode=sftp address=\$ftpServer port=\$ftpPort user=\$ftpUser password=\$ftpPass src-path=\$src dst-path=\$dst upload=yes idle-timeout=90s\"\
    \n        :local state \"Call: /tool fetch mode=sftp address=\$ftpServer port=\$ftpPort user=\$ftpUser src-path=\$src dst-path=\$dst upload=yes idle-timeout=90s\"\
    \n        \$globalNoteMe value=\$state verbose=true\
    \n\
    \n        /file remove [find where name=\$logName]\
    \n        :local jobId [:execute file=\$logName script=\$fetchCmd]\
    \n        :local ticks 0\
    \n        :local protocol \"\"\
    \n\
    \n        :while (([:len [/system script job find where .id=\$jobId]] = 1) && (\$ticks < 90)) do={\
    \n            :set ticks (\$ticks + 1)\
    \n            :delay 1s\
    \n            :if ([:len [/file find where name=\$logName]] = 1) do={\
    \n                :set protocol [/file get [find where name=\$logName] contents]\
    \n            }\
    \n            \$globalNoteMe value=(\"sftp \" . \$src . \" to \" . \$dst . \" waiting \" . \$ticks . \" s\") verbose=true\
    \n        }\
    \n\
    \n        :if ([:len [/system script job find where .id=\$jobId]] = 1) do={\
    \n            /system script job remove \$jobId\
    \n            /file remove [find where name=\$logName]\
    \n            :return (\"sftp-session-cut still running after \" . \$ticks . \" s \" . \$src . \" to \" . \$dst . \" \" . \$protocol)\
    \n        }\
    \n\
    \n        :if ([:len [/file find where name=\$logName]] = 1) do={\
    \n            :set protocol [/file get [find where name=\$logName] contents]\
    \n            /file remove [find where name=\$logName]\
    \n        }\
    \n\
    \n        # missing remote parent dir on canary: uploading uploaded=total then\
    \n        # failure: closing connection: <sftp status: 20> \E2\80\A6 (/tool/fetch; line 1)\
    \n        :local dirHint \" hint: check remote parent dir exists (fetch does not mkdir); or SSH ban\"\
    \n\
    \n        :if ((\$protocol ~ \"status: failed\") || (\$protocol ~ \"sftp status: 20\") || (\$protocol ~ \"timed out\") || (\$protocol ~ \"timeout\")) do={\
    \n            :return (\"sftp-session-cut \" . \$src . \" to \" . \$dst . \" \" . \$protocol . \$dirHint)\
    \n        }\
    \n\
    \n        :if (\$protocol ~ \"status: finished\") do={\
    \n            \$globalNoteMe value=(\"sftp finished \" . \$src . \" to \" . \$dst) verbose=true\
    \n            :return \"\"\
    \n        }\
    \n\
    \n        :return (\"sftp upload failed \" . \$src . \" to \" . \$dst . \" \" . \$protocol . \$dirHint)\
    \n    }\
    \n}\
    \n\
    \n# Example call\
    \n# :put [\$globalOnPrimaryPartition]\
    \n# test if we are boot up from a primary partition (not fallback or recovery); predicate - returns true/false\
    \n:global globalOnPrimaryPartition\
    \n:if (!any \$globalOnPrimaryPartition) do={\
    \n    :global globalOnPrimaryPartition do={\
    \n\
    \n        :global globalNoteMe\
    \n\
    \n        :local partitionName \"primary\"\
    \n        :local onPrimaryPartition false\
    \n        :local state \"\"\
    \n\
    \n        :local partitionsActivated [system/device-mode/get partitions]\
    \n\
    \n        :if (!\$partitionsActivated) do={\
    \n            :set state \"Investigation result - partitions disabled\"\
    \n            \$globalNoteMe value=\$state verbose=true\
    \n            :set onPrimaryPartition true\
    \n            :return \$onPrimaryPartition\
    \n        }\
    \n\
    \n        :local partition\
    \n        :onerror errorDescr in={\
    \n\
    \n            # device may have no /partitions command if it is 16Mb\
    \n            :set partition [/partitions find name=\$partitionName]\
    \n\
    \n        } do={\
    \n\
    \n            :set state \"Investigation result - device has no /partitions submenu\"\
    \n            \$globalNoteMe value=\$state verbose=true\
    \n            :set onPrimaryPartition true\
    \n            :return \$onPrimaryPartition\
    \n        }\
    \n\
    \n        :onerror errorDescr in={\
    \n\
    \n            # test if it exist in /partitions\
    \n            :if ([:len \$partition] > 0) do={\
    \n                :local running [/partition get \$partition running]\
    \n                :if (\$running) do={\
    \n                    :set onPrimaryPartition true\
    \n                    :error \"primary active\"\
    \n                } else={\
    \n                    :set onPrimaryPartition false\
    \n                    :error \"primary inactive\"\
    \n                }\
    \n            } else={\
    \n                :set onPrimaryPartition true\
    \n                :error \"partitions not set\"\
    \n            }\
    \n\
    \n        } do={\
    \n\
    \n            :set state \"Investigation result - \$errorDescr\"\
    \n            \$globalNoteMe value=\$state verbose=true\
    \n\
    \n            :return \$onPrimaryPartition\
    \n        }\
    \n\
    \n        :return \$onPrimaryPartition\
    \n    }\
    \n}\
    \n\
    \n# Example call\
    \n# :local errorDef [\$globalCallSSH \":global globalRemoteIp 1.2.3.4/32\"]\
    \n# operation - returns \"\" on success, error text otherwise; SSH target is taken from \$globalSecret SSH_*\
    \n:global globalCallSSH\
    \n:if (!any \$globalCallSSH) do={\
    \n    :global globalCallSSH do={\
    \n\
    \n        :global globalNoteMe\
    \n        :global globalSecret\
    \n\
    \n        :local asyncCmd \$1\
    \n\
    \n        :if ([:len \$asyncCmd] = 0) do={\
    \n            :return \"RPC: ssh empty command\"\
    \n        }\
    \n\
    \n        :local sshServer \"\$[\$globalSecret get SSH_SERVER]\"\
    \n        :local sshPort \"\$[\$globalSecret get SSH_PORT]\"\
    \n        :local sshUser \"\$[\$globalSecret get SSH_USER]\"\
    \n        :local sshPass \"\$[\$globalSecret get SSH_PASSWORD]\"\
    \n\
    \n        :local state \"\"\
    \n\
    \n        :onerror errorDescr in={\
    \n\
    \n            :set state \"Call: /system ssh-exec address=\$sshServer user=\$sshUser port=\$sshPort command=\\\"\$asyncCmd\\\" as-value\"\
    \n            \$globalNoteMe value=\$state verbose=true\
    \n\
    \n            :local result [/system ssh-exec address=\$sshServer user=\$sshUser password=\$sshPass port=\$sshPort command=\$asyncCmd as-value]\
    \n            :local exitCode ([\$result]->\"exit-code\")\
    \n\
    \n            :if (\$exitCode != 0) do={\
    \n                :set state \"RPC: ssh command returned exit code (\$exitCode)\"\
    \n            } else={\
    \n                # no errors - success operation\
    \n                :set state \"\"\
    \n            }\
    \n\
    \n        } do={\
    \n            :set state \"RPC: ssh error when \$state: \$errorDescr\"\
    \n            \$globalNoteMe value=\$state\
    \n        }\
    \n\
    \n        :return \$state\
    \n    }\
    \n}\
    \n\
    \n# Example call\
    \n# \$globalApplyKnock ip=1.2.3.4 comment=\"doBackup\"\
    \n# opens alist-fw-ssh-allow and clears stale SSH stages; RPC operation - throws on failure\
    \n:global globalApplyKnock\
    \n:if (!any \$globalApplyKnock) do={\
    \n    :global globalApplyKnock do={\
    \n\
    \n        :global globalNoteMe\
    \n\
    \n        # snapshot invocation-scoped named parameters; SSH command literals arrive as strings\
    \n        :local knockIp [:toip \$ip]\
    \n        :local knockComment [:tostr \$comment]\
    \n        :local state \"Validating remote knock parameters\"\
    \n\
    \n        :onerror errorDescr in={\
    \n\
    \n            :if ([:typeof \$knockIp] != \"ip\") do={\
    \n                :error \"remote knock parameter has invalid IP\"\
    \n            }\
    \n\
    \n            :if ([:len \$knockComment] = 0) do={\
    \n                :error \"remote knock parameter has empty comment\"\
    \n            }\
    \n\
    \n            :set state \"Opening SFTP backdoor for \$knockIp\"\
    \n            \$globalNoteMe value=\$state verbose=true\
    \n\
    \n            /ip firewall address-list {\
    \n                remove [find list=alist-fw-ssh-allow address=\$knockIp]\
    \n                add address=\$knockIp list=alist-fw-ssh-allow comment=\$knockComment timeout=5m dynamic=yes\
    \n\
    \n                # the SSH request carrying this call may have advanced a stale stage\
    \n                remove [find list=alist-fw-ssh-stage1 address=\$knockIp]\
    \n                remove [find list=alist-fw-ssh-stage2 address=\$knockIp]\
    \n                remove [find list=alist-fw-ssh-stage3 address=\$knockIp]\
    \n            }\
    \n\
    \n            \$globalNoteMe value=\"Done\" verbose=true\
    \n\
    \n        } do={\
    \n            :set state \"remote knock failed when \$state: \$errorDescr\"\
    \n            \$globalNoteMe value=\$state\
    \n            :error \$state\
    \n        }\
    \n\
    \n        :return \"\"\
    \n    }\
    \n}\
    \n\
    \n# Example call\
    \n# :local errorDef [\$globalKnockKnock \$scriptname]\
    \n# uses SSH_KNOCK_SOURCE_IP only for the remote temporary SSH allow-list;\
    \n# SSH_SERVER remains the DNS target for RPC and SFTP and is routed normally\
    \n# through the selected overlay after DNS resolution\
    \n# returns \"\" on success, error text otherwise\
    \n:global globalKnockKnock\
    \n:if (!any \$globalKnockKnock) do={\
    \n    :global globalKnockKnock do={\
    \n\
    \n        :global globalNoteMe\
    \n        :global globalCallSSH\
    \n        :global globalSecret\
    \n\
    \n        :local comment [:tostr \$1]\
    \n        :if ([:len \$comment] = 0) do={\
    \n            :return \"knockknock: empty comment\"\
    \n        }\
    \n\
    \n        # A2: the SFTP/RPC target stays a DNS name in SSH_SERVER. The tunnel\
    \n        # is selected by ordinary routing after DNS resolution; this value is\
    \n        # only the source IP to open on the remote SSH allow-list.\
    \n        :local knockIp \"\$[\$globalSecret get SSH_KNOCK_SOURCE_IP]\"\
    \n        :if ([:typeof [:toip \$knockIp]] != \"ip\") do={\
    \n            :return \"knockknock: SSH_KNOCK_SOURCE_IP is not an IP address\"\
    \n        }\
    \n\
    \n        :local asyncCmd (\":global globalApplyKnock; \\\$globalApplyKnock ip=\" . \$knockIp . \" comment=\\\"\" . \$comment . \"\\\"\")\
    \n\
    \n        :local state \"Making SFTP backdoor for \$knockIp via SSH_SERVER DNS endpoint\"\
    \n        \$globalNoteMe value=\$state verbose=true\
    \n\
    \n        :local errorDef [\$globalCallSSH \$asyncCmd]\
    \n        :if ([:len \$errorDef] > 0) do={\
    \n            :return \$errorDef\
    \n        }\
    \n\
    \n        :set state \"Success RPC call: \$state\"\
    \n        \$globalNoteMe value=\$state verbose=true\
    \n\
    \n        # remote payload clears stage1/2/3; wait before opening the SFTP batch\
    \n        :set state \"Waiting backdoor for \$knockIp for some seconds..\"\
    \n        \$globalNoteMe value=\$state verbose=true\
    \n        :delay 15s\
    \n\
    \n        :return \"\"\
    \n    }\
    \n}\
    \n\
    \n# Example call\
    \n# \$globalReportRuntimeEnsure\
    \n# initializes report state and report event signals once\
    \n:global globalReportRuntimeEnsure\
    \n:if (!any \$globalReportRuntimeEnsure) do={\
    \n    :global globalReportRuntimeEnsure do={\
    \n\
    \n        :global globalReportRuntimeInitialized\
    \n        :global globalReportIpsecState\
    \n        :global globalReportRouteState\
    \n        :global globalReportRouteValue\
    \n        :global globalReportPingState\
    \n        :global globalReportPingRtt\
    \n        :global globalReportDnsValues\
    \n        :global globalReportClockState\
    \n        :global globalReportStamp\
    \n        :global globalReportUptime\
    \n        :global globalReportVersion\
    \n        :global globalReportPackages\
    \n        :global globalReportDirtyIpsec\
    \n        :global globalReportDirtyPing\
    \n        :global globalReportDirtyRoute\
    \n        :global globalReportDirtyDns\
    \n        :global globalReportDirtyClock\
    \n        :global globalReportControllerTick\
    \n        :global globalReportLastRenderTick\
    \n\
    \n        :if (!any \$globalReportRuntimeInitialized) do={\
    \n            :set globalReportRuntimeInitialized true\
    \n            :set globalReportIpsecState \"unknown\"\
    \n            :set globalReportRouteState \"unknown\"\
    \n            :set globalReportRouteValue \"unknown\"\
    \n            :set globalReportPingState \"unknown\"\
    \n            :set globalReportPingRtt \"unavailable\"\
    \n            :set globalReportDnsValues [:toarray \"\"]\
    \n            :set globalReportClockState \"unknown\"\
    \n            :set globalReportStamp \"INVALID CLOCK\"\
    \n            :set globalReportUptime \"unknown\"\
    \n            :local rosVer [:tonum [:pick [/system resource get version] 0 1]]\
    \n            :if ([:len [/system package find where name=\"system\" and disabled=no]] > 0 and \$rosVer = 6) do={\
    \n                :set globalReportVersion [/system package get system version]\
    \n            }\
    \n            :if ([:len [/system package find where name=\"routeros\" and disabled=no]] > 0 and \$rosVer = 7) do={\
    \n                :set globalReportVersion [/system package get routeros version]\
    \n            }\
    \n            :local packages \"\"\
    \n            /system/package {\
    \n                :foreach pkg in=[find (!disabled)] do={\
    \n                    :local pkgName [get value-name=name \$pkg]\
    \n                    :set packages (\$packages . \" * \" . \$pkgName . \"; \")\
    \n                }\
    \n            }\
    \n            :set globalReportPackages \$packages\
    \n            :set globalReportDirtyIpsec false\
    \n            :set globalReportDirtyPing false\
    \n            :set globalReportDirtyRoute false\
    \n            :set globalReportDirtyDns false\
    \n            :set globalReportDirtyClock false\
    \n            :set globalReportControllerTick 0\
    \n            :set globalReportLastRenderTick 0\
    \n        }\
    \n    }\
    \n}\
    \n\
    \n:global globalReportSignal\
    \n:if (!any \$globalReportSignal) do={\
    \n    :global globalReportSignal do={\
    \n\
    \n        :global globalReportRuntimeEnsure\
    \n        :global globalReportDirtyIpsec\
    \n        :global globalReportDirtyPing\
    \n        :global globalReportDirtyRoute\
    \n        :global globalReportDirtyDns\
    \n        :global globalReportDirtyClock\
    \n\
    \n        \$globalReportRuntimeEnsure\
    \n\
    \n        :if (\$1 = \"ipsec\") do={ :set globalReportDirtyIpsec true }\
    \n        :if (\$1 = \"ping\") do={ :set globalReportDirtyPing true }\
    \n        :if (\$1 = \"route\") do={ :set globalReportDirtyRoute true }\
    \n        :if (\$1 = \"dns\") do={ :set globalReportDirtyDns true }\
    \n        :if (\$1 = \"clock\") do={ :set globalReportDirtyClock true }\
    \n\
    \n        :if ((\$1 != \"ipsec\") and (\$1 != \"ping\") and (\$1 != \"route\") and (\$1 != \"dns\") and (\$1 != \"clock\")) do={\
    \n            :log warning (\"Unknown report domain: \" . [:tostr \$1])\
    \n        }\
    \n    }\
    \n}\
    \n\
    \n:global globalReportRender\
    \n:if (!any \$globalReportRender) do={\
    \n    :global globalReportRender do={\
    \n\
    \n        :global globalReportRuntimeEnsure\
    \n        :global globalReportIpsecState\
    \n        :global globalReportRouteState\
    \n        :global globalReportPingState\
    \n        :global globalReportPingRtt\
    \n        :global globalReportDnsValues\
    \n        :global globalReportClockState\
    \n        :global globalReportStamp\
    \n        :global globalReportUptime\
    \n        :global globalReportVersion\
    \n        :global globalReportPackages\
    \n\
    \n        \$globalReportRuntimeEnsure\
    \n\
    \n        :local renderError \"\"\
    \n        :onerror errorDescr in={\
    \n            :local note \"\"\
    \n            :local clockState [:tostr \$globalReportClockState]\
    \n            :local reportStamp [:tostr \$globalReportStamp]\
    \n            :local uptime [:tostr \$globalReportUptime]\
    \n\
    \n            :set note (\"Ipsec:           \" . [:tostr \$globalReportIpsecState] . \"\\n\")\
    \n            :set note (\$note . \"Route:           \" . [:tostr \$globalReportRouteState] . \"\\n\")\
    \n            :set note (\$note . \"Version:         \" . [:tostr \$globalReportVersion] . \"\\n\")\
    \n            :set note (\$note . \"Uptime:          \" . \$uptime . \"\\n\\n\")\
    \n            :set note (\$note . \"Report refreshed: \" . \$reportStamp . \"\\n\")\
    \n            :set note (\$note . \"Ping:             \" . [:tostr \$globalReportPingRtt] . \"\\n\")\
    \n            :foreach dnsName,dnsValue in=\$globalReportDnsValues do={\
    \n                :set note (\$note . [:tostr \$dnsName] . \":              \" . [:tostr \$dnsValue] . \"\\n\")\
    \n            }\
    \n            :set note (\$note . \"Clock:           \" . \$clockState . \"\\n\")\
    \n            :set note (\$note . [:tostr \$globalReportPackages])\
    \n            /system note set note=\$note\
    \n        } do={\
    \n            :set renderError (\"report render failed: \" . \$errorDescr)\
    \n        }\
    \n\
    \n        :return \$renderError\
    \n    }\
    \n}\
    \n\
    \n"
/system script add dont-require-permissions=yes name=doBackup owner=automation policy=ftp,reboot,read,write,policy,test,password,sensitive,romon source=":local sysname [/system identity get name]\
    \n:local scriptname \"doBackup\"\
    \n:global globalScriptBeforeRun\
    \n\$globalScriptBeforeRun \$scriptname\
    \n\
    \n:global globalNoteMe\
    \n:global globalTgMessage\
    \n:global globalSecret\
    \n:global globalTimestamp\
    \n:global globalCallSftp\
    \n:global globalKnockKnock\
    \n:global globalOnPrimaryPartition\
    \n:local generateOk true\
    \n:local emailOk true\
    \n:local sftpOk true\
    \n:local itsOk true\
    \n:local state \"\"\
    \n:local firstGenerateError \"\"\
    \n:local firstEmailError \"\"\
    \n:local firstSftpError \"\"\
    \n:local generatedArtifacts 0\
    \n\
    \n:local rosVer [:tonum [:pick [/system resource get version] 0 1]]\
    \n:local sysver \"NA\"\
    \n:if ([:len [/system package find where name=\"system\" and disabled=no]] > 0 and \$rosVer = 6) do={\
    \n    :set sysver [/system package get system version]\
    \n}\
    \n:if ([:len [/system package find where name=\"routeros\" and disabled=no]] > 0 and \$rosVer = 7) do={\
    \n    :set sysver [/system package get routeros version]\
    \n}\
    \n\
    \n:local useSysBackup true\
    \n:local useEncryption false\
    \n:local useRawExport true\
    \n\
    \n# paths \E2\80\94 host /REPO/raw is the git clone (same as doDumpTheScripts)\
    \n:local useFtp true\
    \n:local ftpServer \"\$[\$globalSecret get SSH_SERVER]\"\
    \n:local ftpBinRoot \"REPO/raw/bin/\"\
    \n:local useFtpGit true\
    \n:local ftpConfigLatest (\"REPO/raw/src/config/\" . \$sysname . \".safe.rsc\")\
    \n:local configLatestName (\$sysname . \".safe.rsc\")\
    \n:local ramDiskName \"RAM\"\
    \n:local ramDiskPrefix (\$ramDiskName . \"/\")\
    \n:local ramBackupPattern (\"^\" . \$ramDiskPrefix . \"BACKUP-\" . \$sysname . \"-\")\
    \n:local ramConfigLatest (\$ramDiskPrefix . \$configLatestName)\
    \n\
    \n:local sysnote [/system note get note]\
    \n\
    \n:local stamp [\$globalTimestamp]\
    \n\
    \n:local useSmtp true\
    \n:local smtpAddress \"defm.kopcap@gmail.com\"\
    \n:local smtpSubject \"\$sysname Full Backup (\$stamp)\"\
    \n:local smtpBody \"\$sysname full Backup file see in attachment.\\n \$sysnote\"\
    \n\
    \n# preflight\
    \n:if (![\$globalOnPrimaryPartition]) do={\
    \n    :set state \"WARNING: the system booted up from fallback partition - skipping backup!\"\
    \n    :log error \$state\
    \n    \$globalNoteMe value=\$state\
    \n    :error \$state\
    \n}\
    \n\
    \n:if ([:len [/disk find where slot=\$ramDiskName and type=\"tmpfs\"]] = 0) do={\
    \n    :set state \"WARNING: tmpfs '\$ramDiskName' not found - skipping backup!\"\
    \n    :log error \$state\
    \n    \$globalNoteMe value=\$state\
    \n    :error \$state\
    \n}\
    \n\
    \n# SFTP endpoint is checked inside the independent SFTP delivery phase\
    \n:local fname \"BACKUP-\$sysname-\$stamp\"\
    \n\
    \n\$globalNoteMe value=\"Clearing previous backups..\" verbose=true\
    \n/file remove [/file find where name~\$ramBackupPattern]\
    \n/file remove [/file find where name=\$ramConfigLatest]\
    \n\
    \n:onerror errorDescr in={\
    \n\
    \n    :if (\$useSysBackup) do={\
    \n        :set state \"Saving system backup \$fname.backup\"\
    \n        \$globalNoteMe value=\$state verbose=true\
    \n        :if (\$useEncryption) do={\
    \n            # Configure at runtime: \$globalSecret set BACKUP_PASSWORD password=\"YOUR_SECRET\"\
    \n            :local backupPassword \"\$[\$globalSecret get BACKUP_PASSWORD]\"\
    \n            /system backup save name=(\$ramDiskName . \"/\" . \$fname . \".backup\") password=\$backupPassword\
    \n        }\
    \n        :if (!\$useEncryption) do={ /system backup save dont-encrypt=yes name=(\$ramDiskName . \"/\" . \$fname . \".backup\") }\
    \n        :delay 2s\
    \n        \$globalNoteMe value=\"System Backup Finished\" verbose=true\
    \n    }\
    \n\
    \n    :if (\$useRawExport) do={\
    \n        :set state \"Exporting restore text \$fname.unsafe.rsc\"\
    \n        \$globalNoteMe value=\$state verbose=true\
    \n        /export show-sensitive terse file=(\$ramDiskName . \"/\" . \$fname . \".unsafe.rsc\")\
    \n        :delay 2s\
    \n        \$globalNoteMe value=\"Done\" verbose=true\
    \n    }\
    \n\
    \n    :if (\$useFtpGit) do={\
    \n        :set state \"Exporting config source \$configLatestName\"\
    \n        \$globalNoteMe value=\$state verbose=true\
    \n        /export terse file=(\$ramDiskName . \"/\" . \$configLatestName)\
    \n        :delay 2s\
    \n        \$globalNoteMe value=\"Done\" verbose=true\
    \n    }\
    \n\
    \n    :delay 5s\
    \n\
    \n} do={\
    \n    :set state \"Error When \$state: \$errorDescr\"\
    \n    \$globalNoteMe value=\$state\
    \n    :if ([:len \$firstGenerateError] = 0) do={ :set firstGenerateError \$state }\
    \n    :set generateOk false\
    \n}\
    \n\
    \n\
    \n# SMTP delivery is independent from SFTP and knockknock\
    \n:if (\$generateOk) do={\
    \n    :set generatedArtifacts [:len [/file find where name~\$ramBackupPattern]]\
    \n    :if ([:len [/file find name=\$ramConfigLatest]] > 0) do={ :set generatedArtifacts (\$generatedArtifacts + 1) }\
    \n    :if (\$generatedArtifacts = 0) do={\
    \n        :set generateOk false\
    \n        :set firstGenerateError \"no backup artifacts created\"\
    \n    }\
    \n}\
    \n\
    \n:if (\$generateOk and \$useSmtp) do={\
    \n    :foreach backupFile in=[/file find] do={\
    \n        :local buFile [/file get \$backupFile name]\
    \n        :local isUnsafe ([:typeof [:find \$buFile \".unsafe.rsc\"]] != \"nil\")\
    \n        :local isEmailFile (([:typeof [:find \$buFile \".backup\"]] != \"nil\") or ([:typeof [:find \$buFile \".safe.rsc\"]] != \"nil\"))\
    \n        :if ([:typeof [:find \$buFile \$fname]] != \"nil\" and !\$isUnsafe and \$isEmailFile) do={\
    \n            :onerror errorDescr in={\
    \n                :set state \"Uploading \$buFile to SMTP\"\
    \n                \$globalNoteMe value=\$state verbose=true\
    \n                /tool e-mail send to=\$smtpAddress body=\$smtpBody subject=\$smtpSubject file=\$buFile tls=starttls\
    \n                :delay 15s\
    \n                :if ([/tool e-mail get last-status] != \"succeeded\") do={\
    \n                    :error \"e-mail last-status is not succeeded\"\
    \n                }\
    \n                \$globalNoteMe value=\"Done\" verbose=true\
    \n            } do={\
    \n                :set emailOk false\
    \n                :set state \"Error When \$state: \$errorDescr\"\
    \n                \$globalNoteMe value=\$state\
    \n                :if ([:len \$firstEmailError] = 0) do={ :set firstEmailError \$state }\
    \n            }\
    \n        }\
    \n    }\
    \n}\
    \n\
    \n# SFTP delivery is independent from SMTP and may require knockknock\
    \n:if (\$generateOk and \$useFtp) do={\
    \n    :onerror errorDescr in={\
    \n        :local ftpIp [:resolve \"\$ftpServer\"]\
    \n        :if ([:len \$ftpIp] = 0) do={ :error \"FTP server '\$ftpServer' did not resolve\" }\
    \n\
    \n        :set state \"Opening firewall for SFTP (knockknock)\"\
    \n        \$globalNoteMe value=\$state verbose=true\
    \n        :local errorDef [\$globalKnockKnock \$scriptname]\
    \n        :if ([:len \$errorDef] > 0) do={ :error \$errorDef }\
    \n\
    \n        :foreach backupFile in=[/file find] do={\
    \n            :local buFile [/file get \$backupFile name]\
    \n            :if ([:typeof [:find \$buFile \$fname]] != \"nil\") do={\
    \n                :onerror errorDescr in={\
    \n                    :local dst \"\$ftpBinRoot\$buFile\"\
    \n                    :if ([:typeof [:find \$buFile \$ramDiskPrefix]] = \"num\") do={\
    \n                        :set dst (\"\$ftpBinRoot\" . [:pick \$buFile [:len \$ramDiskPrefix] [:len \$buFile]])\
    \n                    }\
    \n                    :set state \"Uploading \$buFile to SFTP (\$dst)\"\
    \n                    \$globalNoteMe value=\$state verbose=true\
    \n                    :local errorDef [\$globalCallSftp \$buFile \$dst]\
    \n                    :if ([:len \$errorDef] > 0) do={ :error \$errorDef }\
    \n                    \$globalNoteMe value=\"Done\" verbose=true\
    \n                } do={\
    \n                    :set sftpOk false\
    \n                    :set state \"Error When \$state: \$errorDescr\"\
    \n                    \$globalNoteMe value=\$state\
    \n                    :if ([:len \$firstSftpError] = 0) do={ :set firstSftpError \$state }\
    \n                }\
    \n            }\
    \n        }\
    \n\
    \n        :if ([:len [/file find name=\$ramConfigLatest]] > 0) do={\
    \n                :set state \"Uploading \$configLatestName to SFTP (\$ftpConfigLatest)\"\
    \n                \$globalNoteMe value=\$state verbose=true\
    \n                :local errorDef [\$globalCallSftp \$ramConfigLatest \$ftpConfigLatest]\
    \n                :if ([:len \$errorDef] > 0) do={ :error \$errorDef }\
    \n                \$globalNoteMe value=\"Done\" verbose=true\
    \n            }\
    \n    } do={\
    \n        :set sftpOk false\
    \n        :set state \"Error When SFTP delivery: \$errorDescr\"\
    \n        \$globalNoteMe value=\$state\
    \n        :if ([:len \$firstSftpError] = 0) do={ :set firstSftpError \$state }\
    \n    }\
    \n}\
    \n\
    \n:if (!\$generateOk or !\$emailOk or (\$useFtp and !\$sftpOk)) do={\
    \n    :set itsOk false\
    \n}\
    \n\
    \n\$globalNoteMe value=\"Housekeeping..\" verbose=true\
    \n/file remove [/file find where name~\$ramBackupPattern]\
    \n/file remove [/file find where name=\$ramConfigLatest]\
    \n\
    \n:local inf \"\"\
    \n:if (\$itsOk) do={\
    \n    :set inf \"\E2\9C\93 SUCCESS \$scriptname on \$sysname: backup generated, email sent\"\
    \n    :if (\$useFtp) do={ :set inf (\$inf . \", SFTP uploaded\") }\
    \n} else={\
    \n    :set inf \"\E2\9C\97 FAILED \$scriptname on \$sysname:\"\
    \n    :if ([:len \$firstGenerateError] > 0) do={ :set inf (\$inf . \" backup generation failed: \" . \$firstGenerateError) }\
    \n    :if (!\$emailOk) do={ :set inf (\$inf . \" email failed: \" . \$firstEmailError) } else={ :set inf (\$inf . \" email sent successfully\") }\
    \n    :if (\$useFtp) do={\
    \n        :if (!\$sftpOk) do={ :set inf (\$inf . \" SFTP failed: \" . \$firstSftpError) } else={ :set inf (\$inf . \" SFTP uploaded successfully\") }\
    \n    }\
    \n}\
    \n\
    \n\$globalNoteMe value=\$inf\
    \n\
    \n:if (!\$itsOk) do={\
    \n    \$globalTgMessage value=\$inf\
    \n    :error \$inf\
    \n}\
    \n"
/tool bandwidth-server set enabled=no
/tool e-mail set from=defm.kopcap@gmail.com port=587 server=smtp.gmail.com tls=starttls user=defm.kopcap@gmail.com
/user group set read policy=local,telnet,ssh,read,test,winbox,password,web,sniff,api,romon,rest-api,!ftp,!reboot,!write,!policy,!sensitive
/user group set write policy=local,telnet,ssh,read,write,test,winbox,password,web,sniff,api,romon,rest-api,!ftp,!reboot,!policy,!sensitive
/user ssh-keys add info=defm.kopcap@gmail.com key="ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCRbcC8A5o2MJAS3p2RzOQQqZnKkY+QQ0R2Kl7QU24HXoXk3ADmGoyfRy44hJH7k3bHNQTxwYtioqPHeFqATHUbi7WggQ0TBEql19KlhRVcnonjVrX6G+wIh4suzDJgNy6E8/a2tXBMlVBb35c1+dVxPB1CWAY3HfdSKyv/OTjtSlwjTOPTZDtp3e+3emd7xHdYzcnGZ45YQ9VIL+z9vi5rYGGH1njCFomg/Rbfopj7M+uHQOWccpAwGVJ+ogm9HQ6sSpIvWrDLdLHnIHZwzNRSDMfCdRBitkK/5bbCn2iACUSadaTwOgNEtyVefkDn//Ub3IQpQeWOG8BtAVtkpq+9pN0OiiBvuOHyReA8kslin7NRIqG4wXc6tiQpntjxh+0Nocj6r6S9DCW9sO8oqBxwdZHiQhnKV/iF2m4IkgwMabRkrDxqFZteDOtiXuzhJup+6Ixl2vFh4YEbJ/+3OOvTqduAlXkd62hjEX9+UwVS7vk4T3i7VBYOdhorLsoeuF7rAeT6zj8G68hjTPshZtqLNDkw9ncjYGCdO4auDIkzL5snAioRD90ZuXKyCSnDUp8gljmRz588l4AxpfRc5Iig1hyCndMid/HevLZVHK210U+bk9dJT9iRsb8Cvi7h9rjTy0OOXtftHQ4RlGS8Jo1g66LxUmCu//RY7ywcBbCkuw== defm.kopcap@gmail.com" user=owner
/user ssh-keys add info=automation@workstation key="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF6lqaeSpKSDJC8QqKps+/mJoXVZdffcuVWtzCFFU++w automation@workstation" user=automation
/interface bridge port add bridge=docker-infrastructure-br comment="Prepared edge container VETH" interface=veth-edge-container-150
/interface bridge port add bridge=docker-infrastructure-br comment="Prepared edge container VETH" interface=veth-edge-container-160
/interface bridge port add bridge=docker-infrastructure-br comment="Prepared edge container VETH" interface=veth-edge-container-170
/interface bridge port add bridge=docker-infrastructure-br comment="Prepared edge container VETH" interface=veth-edge-container-180
