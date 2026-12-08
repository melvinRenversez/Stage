cat << EOF >> /etc/config/network
config wireguard_WG_CLI 'rut241'
        option public_key 'lAi0ftF1zhSBhU6BnD6OnF/9F6eGNRp/JDNaybzaMkM='
        list allowed_ips '10.200.1.2'
        option description 'Conf with vpn connection and ssh'
        option route_allowed_ips '1'
        option force_tunlink '0'
        option tunlink 'any'
EOF
uci commit network
/etc/init.d/network reload
ifdown WG_CLI
ifup WG_CLI
