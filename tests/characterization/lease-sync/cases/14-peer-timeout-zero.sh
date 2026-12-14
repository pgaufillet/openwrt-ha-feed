# peer_timeout of 0: refused, nothing generated
uci set lease-sync.config.enabled=1
uci add_list lease-sync.config.peer=172.30.0.11
uci set lease-sync.config.peer_timeout=0
