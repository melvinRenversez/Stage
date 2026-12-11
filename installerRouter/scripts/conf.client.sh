cat << EOF >> /etc/config/network
config interface 'BESTTIC'
        option public_key 'rrJdkh4ocIPfv5ihYwXY8Ha5eo0KoDY709PUYCXlyiE='
        option private_key 'IOlkbLKrpn0vdrI0fvum2iJsRnkag+eD9C50n4X4wV8='
        option listen_port '51821'
        option proto 'wireguard'
        list addresses '10.200.1.2/24'
        option disabled '0'

config wireguard_BESTTIC 'Server'
        option endpoint_host '31.43.187.205'
        option endpoint_port '51821'
        option public_key 'zUjU7aWyZLwl5Zl5a9vPd+s8Vi1yMsdNSKEWk3rOnhU='
        option route_allowed_ips '1'
        option persistent_keepalive '25'
        list allowed_ips '10.200.1.1/32'
        option description 'BESTTIC - WIREGUARD SERVER'
        option tunlink 'any'
        option force_tunlink '0'
        option preshared_key 'y5pluz4OffLm9KjQxP4vhLPoHWn7T4lDffLm/SS+C7o='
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
iptables -t nat -A prerouting_wireguard_rule -d 10.201.2.0/24 -j NETMAP --to 192.168.20.0/24
iptables -t nat -A postrouting_wireguard_rule -s 192.168.20.0/24 -j NETMAP --to 10.201.2.0/24
EOF
/etc/init.d/firewall restart
