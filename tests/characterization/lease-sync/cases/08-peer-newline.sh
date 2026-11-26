# Newline in a peer, which would add a line to the generated config:
# refused, nothing generated
uci set lease-sync.config.enabled=1
uci add_list lease-sync.config.peer='172.30.0.11
sync_port=1'
