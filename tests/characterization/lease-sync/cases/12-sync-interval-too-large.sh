# sync_interval whose milliseconds overflow the daemon's int timer: refused
uci set lease-sync.config.enabled=1
uci add_list lease-sync.config.peer=172.30.0.11
uci set lease-sync.config.sync_interval=2147484
