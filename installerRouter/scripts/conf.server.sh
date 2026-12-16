cat << EOF >> /etc/config/network
config wireguard_WG_CLI 'rtr'
        option public_key 'qFtYVsblg64myiWWHqK/dd+3TH4HpbCaHqplJOvTp3g='
        list allowed_ips '10.200.78.3/32'
        list allowed_ips '10.201.3.0/24'
        option description 'rtr'
        option route_allowed_ips '1'
        option force_tunlink '0'
        option tunlink 'any'
        option preshared_key 'yVJgzvhhcSTZ4hqZLMLY1bCuTkfrz2OdXS5xywph+v0='
EOF
uci commit network
/etc/init.d/network reload
ifdown WG_CLI
ifup WG_CLI
