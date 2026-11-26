# Non-numeric sync_port: refused, nothing generated
uci set lease-sync.config.enabled=1
uci add_list lease-sync.config.peer=172.30.0.11
uci set lease-sync.config.sync_port=53x8
