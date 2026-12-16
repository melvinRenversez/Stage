cat << EOF >> /etc/config/network
config interface 'BESTTIC'
        option public_key 'qFtYVsblg64myiWWHqK/dd+3TH4HpbCaHqplJOvTp3g='
        option private_key '0F2FOe31xyKMZOfHxGdCu5MLfknNMxbBhkWAM8PN9H8='
        option listen_port '51821'
        option proto 'wireguard'
        list addresses '10.200.78.3/24'
        option disabled '0'

config wireguard_BESTTIC 'Server'
        option endpoint_host '31.43.187.205'
        option endpoint_port '51821'
        option public_key '5d0omNUKaXY2YlPWOQO2IQSk5jiQFjjios2QIelKRWw='
        option route_allowed_ips '1'
        option persistent_keepalive '25'
        list allowed_ips '10.200.1.1/32'
        option description 'BESTTIC - WIREGUARD SERVER'
        option tunlink 'any'
        option force_tunlink '0'
        option preshared_key 'yVJgzvhhcSTZ4hqZLMLY1bCuTkfrz2OdXS5xywph+v0='
EOF
uci add firewall zone
uci set firewall.@zone[-1].name='wireguard'
uci set firewall.@zone[-1].network='BESTTIC'
uci set firewall.@zone[-1].input='ACCEPT'
uci set firewall.@zone[-1].output='ACCEPT'
uci set firewall.@zone[-1].forward='REJECT'
uci set firewall.@zone[0].masq='1'
uci commit firewall
uci commit network
/etc/init.d/network reload
ifdown BESTTIC
ifup BESTTIC
opkg update
opkg install iptables-mod-nat-extra kmod-ipt-nat
modprobe xt_NETMAP
cat >> /etc/firewall.user << 'EOF'

# BESTTIC - WireGuard NETMAP
iptables -t nat -A prerouting_wireguard_rule -d 10.201.3.0/24 -j NETMAP --to 192.168.40.0/24
iptables -t nat -A postrouting_wireguard_rule -s 192.168.40.0/24 -j NETMAP --to 10.201.3.0/24
EOF
/etc/init.d/firewall restart
