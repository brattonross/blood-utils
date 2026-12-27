# btimer

```text
btimer 0.1.0 — countdown timer and stopwatch

usage: btimer [options] [TIME]

TIME is a duration such as '10', '5m', '1h 5m 30s', or a stopwatch when omitted.

options:
  -h, --help       show this help
  -v, --version    show the version
```

## Build and test

```sh
blood check tools/btimer
blood lint tools/btimer
blood test tools/btimer
blood build btimer.main -o btimer
```

Build and install from the workspace root with `./build.sh` or `./install.sh`.
