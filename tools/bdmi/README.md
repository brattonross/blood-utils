# bdmi

```text
bdmi 0.1.0 — read SMBIOS/DMI information from sysfs without root

usage: bdmi [options]

options:
  -s, --string FIELD   print one field (dmidecode -s compatible name)
  -a, --all            include fields that are root-only (shown as unavailable)
      --list           list supported fields
  -h, --help           show this help
  -v, --version        show the version
```

## Build and test

```sh
blood check tools/bdmi
blood lint tools/bdmi
blood test tools/bdmi
blood build bdmi.main -o bdmi
```

Build and install from the workspace root with `./build.sh` or `./install.sh`.
