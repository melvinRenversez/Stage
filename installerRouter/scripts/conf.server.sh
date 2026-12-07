cat << EOF >> /etc/config/network
config wireguard_WG_CLI 'routeur'
        option public_key 'tyW15NewsaBn7dQYjmc9t4nHhxezIBEf36ZBzvPNkiI='
        list allowed_ips '10.200.1.2'
        option description 'description'
        option route_allowed_ips '1'
        option force_tunlink '0'
        option tunlink 'any'
EOF
uci commit network
/etc/init.d/network reload
ifdown WG_CLI
ifup WG_CLI
