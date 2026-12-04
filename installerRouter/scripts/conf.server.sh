cat << EOF >> /etc/config/network
config wireguard_WG_CLI 'script'
        option public_key 'Dc5UwbnFGzo5CfQPSyAgIPtIDzrz2B/zFkYOEKeZxyk='
        list allowed_ips '10.200.1.2'
        option description 'ssh'
        option route_allowed_ips '1'
        option force_tunlink '0'
        option tunlink 'any'
EOF
uci commit network
/etc/init.d/network reload
ifdown WG_CLI
ifup WG_CLI
