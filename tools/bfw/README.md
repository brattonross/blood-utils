# bfw

```text
bfw 0.1.0 — compile simple firewall rules to nftables

usage: bfw [options] RULES_FILE

options:
      --check      validate the generated ruleset with nftables (unprivileged)
  -h, --help       show this help
  -v, --version    show the version

rule syntax:
  policy input drop|accept
  policy forward drop|accept
  policy output drop|accept
  allow in iface NAME
  allow out iface NAME
  allow in  [tcp|udp|icmp] [from ADDR] [to ADDR] [port PORTS]
  allow out [tcp|udp|icmp] [from ADDR] [to ADDR] [port PORTS]

ADDR is an IPv4/IPv6 address or CIDR prefix, or 'any'.
PORTS is a comma-separated list of ports or ranges (for example 80,443 or 1000-2000).
```

The tool compiles firewall rules to nftables output; it does not apply rules automatically.

## Build and test

```sh
blood check tools/bfw
blood lint tools/bfw
blood test tools/bfw
blood build bfw.main -o bfw
```

Build and install from the workspace root with `./build.sh` or `./install.sh`.
