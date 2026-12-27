# btorrent

```text
btorrent 0.1.0 — BitTorrent torrent inspector and piece verifier

usage: btorrent info FILE.torrent
       btorrent verify FILE.torrent DATA_FILE

info options:
  prints announce URL, name, length, piece length, piece count and infohash
verify options:
  verifies every piece SHA-1 against the data file

  -h, --help       show this help
  -v, --version    show the version
```

Currently an offline torrent inspector and piece verifier; it does not download from peers.

## Build and test

```sh
blood check tools/btorrent
blood lint tools/btorrent
blood test tools/btorrent
blood build btorrent.main -o btorrent
```

Build and install from the workspace root with `./build.sh` or `./install.sh`.
