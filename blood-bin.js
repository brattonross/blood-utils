const version = "0.0.23"
const mac = thorn.platform === "darwin-arm64"
const release = `https://github.com/anomalyco/blood/releases/download/v${version}`

export default thorn.build({
  name: "blood-bin",
  version,
  source: {
    url: `${release}/blood-${version}-${mac ? "macos-arm64" : "linux-x86_64"}.tar.gz`,
    checksums: `${release}/SHA256SUMS.txt`,
    strip: 0,
  },
  script: `
    mkdir -p "$out/bin" "$out/lib/blood"
    for f in blood blood-dev std-store share README.md THIRD-PARTY-NOTICES.md LICENSE UNICODE-LICENSE.txt; do
      if [ -e "$f" ]; then cp -R "$f" "$out/lib/blood/"; fi
    done
    test -x "$out/lib/blood/blood"
    test -s "$out/lib/blood/std-store/sysroot.k2"
    cat > "$out/bin/blood" <<'WRAP'
#!/bin/sh
case $0 in
  */*) here=\${0%/*} ;;
  *) here=. ;;
esac
here=$(cd "$here/.." && pwd)
if [ -z "$BLOOD_CC" ]; then
  for c in /usr/bin/clang /usr/local/bin/clang /opt/homebrew/opt/llvm/bin/clang; do
    if [ -x "$c" ]; then BLOOD_CC=$c; export BLOOD_CC; break; fi
  done
fi
exec "$here/lib/blood/blood" "$@"
WRAP
    chmod +x "$out/bin/blood"
  `,
})
