#!/usr/bin/env bash
set -euo pipefail

generator="$(dirname "$0")/help.rs"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/stable" "$tmp/nightly"

# Both versions have "forge build". Only nightly has "forge cache build".
cat > "$tmp/nightly/forge" <<'EOF'
#!/usr/bin/env bash
case "$*" in
  --help) printf 'Forge\n\nCommands:\n  build\n  cache\n' ;;
  'cache --help')
    echo 'Manage the cache'
    if [[ "$0" == */nightly/* || -n "${PROMOTED:-}" ]]; then
      printf '\nCommands:\n  build\n'
    fi ;;
  'build --help'|'cache build --help')
    printf 'Read input with read value <<< text\n\nUsage: forge build\n  Example: read value <<< text\n' ;;
  *) exit 1 ;;
esac
EOF
chmod +x "$tmp/nightly/forge"
cp "$tmp/nightly/forge" "$tmp/stable/forge"

generate() {
  "$generator" --out-dir "$tmp/pages" "$@" "$tmp/nightly/forge"
}

generate --stable-bin-dir "$tmp/stable"
grep -q 'Nightly only' "$tmp/pages/cache/build.mdx"
# MDX parses bare angle brackets as tags. The terminal block must stay literal.
grep -qx 'Read input with read value &lt;&lt;&lt; text' "$tmp/pages/build.mdx"
grep -qx '  Example: read value <<< text' "$tmp/pages/build.mdx"
if grep -q 'Nightly only' "$tmp/pages/build.mdx"; then
  echo 'A stable command was marked as nightly' >&2
  exit 1
fi

PROMOTED=1 generate --stable-bin-dir "$tmp/stable"
grep -q "## forge cache build" "$tmp/pages/cache/build.mdx"
if grep -q 'Nightly only' "$tmp/pages/cache/build.mdx"; then
  echo 'The nightly marker survived promotion to stable' >&2
  exit 1
fi

generate
if grep -q 'Nightly only' "$tmp/pages/cache/build.mdx"; then
  echo 'A local build without a stable comparison added a marker' >&2
  exit 1
fi

if generate --stable-bin-dir "$tmp/missing" 2>/dev/null; then
  echo 'A missing stable binary should fail the comparison' >&2
  exit 1
fi
