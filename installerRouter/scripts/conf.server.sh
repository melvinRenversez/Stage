cat << EOF >> /etc/config/network
config wireguard_WG_CLI 'RUT241'
        option public_key 'qG3rr0gJep6n72ifzg5R94t6Pa4pGfwxiEZGzl9o/zA='
        list allowed_ips '10.200.1.2'
        option description 'Created with VPN connection'
        option route_allowed_ips '1'
        option force_tunlink '0'
        option tunlink 'any'
EOF
uci commit network
/etc/init.d/network reload
ifdown WG_CLI
ifup WG_CLI
