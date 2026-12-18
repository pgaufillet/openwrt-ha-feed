# Changelog

All notable changes to this feed are documented in this file. Each entry
is a feed release (git tag `vX.Y.Z`) and lists the package versions it
ships. lease-sync and owsync live in their own repositories: this file
gives their version and links to their changelog.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Feed tags follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html):
the major version changes when an upgrade needs action (configuration
schema change, all nodes upgraded together). Each package keeps its own
version.

## [2.0.1] - Unreleased

Security and bug fix release: dnsmasq-ha gets the dnsmasq security
fixes of OpenWrt 25.12, and lease-sync 1.2.2 fixes its OpenWrt service.
The configuration is unchanged and nodes can be upgraded one at a time,
but dnsmasq, and lease-sync where ha-cluster runs it, must be restarted
afterwards (see [Upgrading](#upgrading-to-201)).

| Package | 2.0.0 | 2.0.1 |
|---------|-------|-------|
| `ha-cluster` | 2.0.0-r2 | 2.0.0-r2 |
| `luci-app-ha-cluster` | 2.0.0-r2 | 2.0.0-r2 |
| `lease-sync` | 1.2.1-r2 | 1.2.2-r1 ([changelog](https://github.com/pgaufillet/lease-sync/blob/v1.2.2/CHANGELOG.md)) |
| `owsync` | 1.3.0-r2 | 1.3.0-r2 |
| `dnsmasq-ha` | 2.93-r1 | 2.93-r2 |

### dnsmasq-ha
- The security fixes OpenWrt 25.12 backported to dnsmasq 2.93:
  CVE-2026-93006, CVE-2026-93007, CVE-2026-93008, CVE-2026-93009,
  CVE-2026-93011 and CVE-2026-133730, and fixes for a double free,
  use-after-free bugs, information disclosure, heap out-of-bounds reads
  and writes, DNSSEC validation bypasses, a DHCPv6 infinite loop, a TFTP
  directory escape and unchecked characters passed to the DHCP script in
  `DNSMASQ_SUPPLIED_HOSTNAME`.
- A DHCP client can no longer register the DNS name `wpad` by sending a
  hostname such as `wpad.lan`, which the default bogus hostname block
  let through.
- Queries to upstream DNS servers use connected UDP sockets, which
  makes forged replies harder to inject (SAD DNS).
- Also from OpenWrt: reloads on SIGHUP are no longer slow.

### lease-sync
Daemon 1.2.2:
- A malformed MAC address received from a peer is no longer passed to
  dnsmasq: the node keeps the MAC it holds for that lease, or ignores
  the message if it holds none.
- The plain mode and missing key errors name the UCI option to set, and
  the key command works with OpenWrt's BusyBox.

Package:
- The configuration generated for the standalone service moves from
  `/etc/lease-sync/config` on flash to `/var/etc/lease-sync.conf` in
  RAM. It is created readable by root only and removed when the service
  stops. The old file, which may hold the key, is kept but no longer
  used: a note says so at each package install or upgrade until you
  remove it.
- DHCPv6 leases with an IAID of 2^31 or more replicate with their IAID.
  They reached the peers with IAID 0, so a peer stored the wrong IAID or
  its dnsmasq refused the lease.
- Every field of a lease event is escaped: a quote in a field other than
  the hostname made the event invalid, and the lease was not synced.
- Lease events no longer carry a node id, which the daemon does not
  read: on a node without `br-lan` and the `hostname` command, each
  event printed "hostname: not found". The hotplug script logs them at
  debug level instead of info.
- The standalone service restarts when its configuration or the daemon
  binary changes, so a package upgrade runs the new daemon. A reload
  with the configuration unchanged, or a change to
  `/etc/config/network`, no longer restarts it.
- New `bind_address` option for the standalone service.
- The `node_id` option of the standalone service is gone: the daemon
  always replaced it with the id it generates.
- Invalid values in `/etc/config/lease-sync` (a port out of range, a
  log level outside 0-3, a newline in a value) are refused: the service
  logs the faulty option and does not start.
- The message for a disabled standalone service names it: on
  ha-cluster nodes, it read as if lease sync were off. The peer count
  is logged on one line.
- The advice to restart dnsmasq is printed after the first install
  only. It and the package description say that without ha-cluster,
  dnsmasq needs `script-on-renewal` for lease renewals to be synced.

### Upgrading to 2.0.1
- `apk upgrade` restarts neither dnsmasq nor the lease-sync that
  ha-cluster runs. The standalone lease-sync service restarts by itself.
- Where ha-cluster runs lease-sync, run `/etc/init.d/ha-cluster restart`
  or reboot the node. The ha-cluster restart also restarts dnsmasq. On
  the MASTER, the VIPs move to the peer.
- On the other nodes, run `/etc/init.d/dnsmasq restart` for the
  security fixes to take effect.
- Values in `/etc/config/lease-sync` that 2.0.0 ignored or accepted,
  such as a `sync_interval` of 0 or a `log_level` above 3, now keep the
  standalone service from starting: check the file before upgrading.
  `logread -e lease-sync` names the faulty option.
- `/etc/lease-sync/` can be removed from `/etc/sysupgrade.conf`.

## [2.0.0] - 2026-10-24

Before upgrading from 1.0.x, read
[Upgrading from 1.0.x to 2.0.0](ha-cluster/README.md#upgrading): the
configuration is migrated in place, and all nodes must be upgraded
together, BACKUP nodes first: the upgrade restarts keepalived once.

Builds for OpenWrt 25.12 should use the feed's new `openwrt-25.12`
branch: `master` now follows OpenWrt `main` (see
[Add the Feed](README.md#add-the-feed)).

| Package | 1.0.0 | 2.0.0 |
|---------|-------|-------|
| `ha-cluster` | 1.0.0 | 2.0.0 |
| `luci-app-ha-cluster` | 1.0.0 | 2.0.0 |
| `lease-sync` | 1.0.0 | 1.2.1 ([changelog](https://github.com/pgaufillet/lease-sync/blob/v1.2.1/CHANGELOG.md)) |
| `owsync` | 1.2.0 | 1.3.0 ([changelog](https://github.com/pgaufillet/owsync/blob/v1.3.0/CHANGELOG.md)) |
| `dnsmasq-ha` | 2.90 | 2.93 |

### Platform
- Feed branches: `master` follows OpenWrt `main`, `openwrt-25.12` follows
  OpenWrt 25.12.
- OpenWrt 25.12 and its apk package manager. OpenWrt 24.10 (opkg) is no
  longer supported.
- Docker build environment based on the OpenWrt SDK, for any target and
  stable release, with parallel and incremental builds.
- The feed can be hosted as a signed apk repository (key generation in
  the README).
- `scripts/install-ha-cluster.sh` installs the cluster on a router and
  swaps dnsmasq for dnsmasq-ha once every dependency is in place. It no
  longer installs `kmod-ipt-ipset`.

### dnsmasq-ha
- Updated to dnsmasq 2.93: fixes CVE-2026-2291, CVE-2026-4890,
  CVE-2026-4891, CVE-2026-4892, CVE-2026-4893 and CVE-2026-5172.
- Follows the stock OpenWrt 25.12 dnsmasq package: same `files/` and
  patches, built with the dnsmasq-full default options (nftset, no ipset,
  TFTP).
- ubus lease methods: fixed an out-of-bounds write in the `get_leases`
  MAC formatting, hardened input handling, and `add_lease` rejects an
  `is_temporary` mismatch.

### ha-cluster
Configuration (breaking, migrated on upgrade except the first item):
- VRRP settings move to `vrrp_instance` sections; each VIP names its
  instance, and the VIPs of an instance fail over together. A
  configuration from the 1.0.0 tag, with `vrid` and `priority` on each
  VIP, is not converted: recreate its VIPs after upgrading.
- `service` sections become `sync_group` sections.
- Lease sync has its own global switch, `lease_sync`, instead of the DHCP
  group's `sync_leases`.
- Peer `sync_enabled '0'` becomes `vrrp_only '1'`.
- Removed: the wireless sync group, `sync_method`,
  `lease_sync_persist_interval`.

Behaviour:
- A VIP without an `enabled` option is enabled, as LuCI shows it.
- owsync and lease-sync are optional: each runs only when installed and
  needed. A daemon that is needed but not installed is logged as a
  warning.
- With unicast peers, an IPv6-only instance runs as `<name>` with its own
  VRID (no longer `<name>_v6` with VRID+128); with IPv6 unicast peers and
  IPv4 VIPs only, the instance advertises no address. Unicast VRRP keeps
  one address family per instance.
- A warning when dnsmasq is authoritative while leases or the DHCP
  configuration are synced.
- keepalived is reloaded on a configuration change, dnsmasq is restarted
  only when its overlay changed, and package upgrades keep the boot state.
- The generated `keepalived.conf` is created with mode 0600.

### luci-app-ha-cluster
- Pages follow the new configuration model: VRRP instances, VIPs per
  instance (IPv4 and IPv6), sync groups.
- Status page: role per VRRP instance, the daemons the configuration
  needs, and a retried keepalived dump (the role is no longer shown as
  UNKNOWN after an empty dump).
- Layout for phones, theme fixes, no default values written to the
  configuration, corrected unicast help texts.

### lease-sync package
- The standalone init script passes the security options to the daemon
  and keeps the boot state across upgrades.

### Documentation
- Package links in the README and a dnsmasq-ha README.
- Upgrade notes, attended sysupgrade, DHCP prerequisites, and the known
  limits (one dnsmasq section, unicast derivation).

## [1.0.0] - 2026-03-02

Initial release, for OpenWrt 24.10: `ha-cluster` 1.0.0,
`luci-app-ha-cluster` 1.0.0, `lease-sync` 1.0.0, `owsync` 1.2.0,
`dnsmasq-ha` 2.90.
