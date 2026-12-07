# Disabled while a config from an earlier start is left: the start
# removes it, as procd then drops the running instance
mkdir -p /var/etc
echo 'sync_port=5378' > /var/etc/lease-sync.conf
