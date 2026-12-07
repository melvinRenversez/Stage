cat << EOF >> /etc/config/network
config wireguard_WG_CLI 'WAN'
        option public_key 'ZHadKvvlkuF2+6GeeNj5K0u1OL41v3vi4nuypAKY8g0='
        list allowed_ips '10.200.1.2'
        option description 'Test Wan'
        option route_allowed_ips '1'
        option force_tunlink '0'
        option tunlink 'any'
EOF
uci commit network
/etc/init.d/network reload
ifdown WG_CLI
ifup WG_CLI
