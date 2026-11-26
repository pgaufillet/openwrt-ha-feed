# log_level above debug (3): refused, nothing generated
uci set lease-sync.config.enabled=1
uci add_list lease-sync.config.peer=172.30.0.11
uci set lease-sync.config.log_level=4
