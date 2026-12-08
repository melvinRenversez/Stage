cat << EOF >> /etc/config/network
config interface 'BESTTIC'
        option public_key 'lAi0ftF1zhSBhU6BnD6OnF/9F6eGNRp/JDNaybzaMkM='
        option private_key 'SFh8bcgnDFXnpc2cC/7Th/dYJLTTC1/3Gzzobj7jwk0='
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
EOF
uci add firewall zone
uci set firewall.@zone[-1].name='wireguard'
uci set firewall.@zone[-1].network='BESTTIC'
uci set firewall.@zone[-1].input='ACCEPT'
uci set firewall.@zone[-1].output='ACCEPT'
uci set firewall.@zone[-1].forward='REJECT'
uci set firewall.@zone[-1].enabled='1'
uci commit firewall
/etc/init.d/firewall restart
uci commit network
/etc/init.d/network reload
ifdown BESTTIC
ifup BESTTIC
