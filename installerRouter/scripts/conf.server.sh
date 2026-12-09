cat << EOF >> /etc/config/network
config wireguard_WG_CLI 'rut241'
        option public_key 'wEsmI+ukOFa4RGQVFAWJK4Q9Sx2WAnsD94pLBPXH8gw='
        list allowed_ips '10.200.1.2'
        option description 'preshared key'
        option route_allowed_ips '1'
        option force_tunlink '0'
        option tunlink 'any'
        option preshared_key '4IAHFn2S66EX4nQsn+r3dZ2buUw+OYJb23ZT14kws48='
EOF
uci commit network
/etc/init.d/network reload
ifdown WG_CLI
ifup WG_CLI
