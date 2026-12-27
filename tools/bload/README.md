# bload

```text
Systemd unit generator for zram swap devices.

Usage: bload --setup-device <device>
       bload --reset-device <device>
       bload dir1 [dir2 dir3]

  [dir] ...   Target directory for generated units
      --setup-device <device>  Set up a single device
      --reset-device <device>  Reset (destroy) a device
  -h, --help                   Show this help
  -V, --version                Show the version
```

The system-level generator installation is separate from the CLI tool.

## Build and test

```sh
blood check tools/bload
blood lint tools/bload
blood test tools/bload
blood build bload.main -o bload
```

Build and install from the workspace root with `./build.sh` or `./install.sh`.
