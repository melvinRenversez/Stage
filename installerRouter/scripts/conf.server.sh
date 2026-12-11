cat << EOF >> /etc/config/network
config wireguard_WG_CLI 'NAT'
        option public_key 'rrJdkh4ocIPfv5ihYwXY8Ha5eo0KoDY709PUYCXlyiE='
        list allowed_ips '10.200.1.2/32'
        list allowed_ips '10.201.2.0/24'
        option description 'NAT'
        option route_allowed_ips '1'
        option force_tunlink '0'
        option tunlink 'any'
        option preshared_key 'y5pluz4OffLm9KjQxP4vhLPoHWn7T4lDffLm/SS+C7o='
EOF
uci commit network
/etc/init.d/network reload
ifdown WG_CLI
ifup WG_CLI
