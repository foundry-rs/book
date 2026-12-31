#!/usr/bin/env bash
set -euo pipefail

generator="$(dirname "$0")/help.rs"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/stable" "$tmp/nightly"

# Both versions have "forge build" with different options. Only nightly has "forge cache build".
# "forge index" checks the file name of a page that would otherwise replace its folder's URL.
cat > "$tmp/nightly/forge" <<'EOF'
#!/usr/bin/env bash
case "$*" in
  --help)
    printf 'Forge\n\nUsage: forge [OPTIONS]\n\nCommands:\n  build\n  cache\n  index\n\nOptions:\n      --azure\n'
    if [[ "$0" == */nightly/* || -n "${PROMOTED:-}" ]]; then
      echo '      --global'
    fi ;;
  'cache --help')
    echo 'Manage the cache'
    if [[ "$0" == */nightly/* || -n "${PROMOTED:-}" ]]; then
      printf '\nCommands:\n  build\n'
    fi ;;
  'build --help'|'cache build --help')
    printf 'Read input with read value <<< text\n\nUsage: forge build\n  Example: read value <<< text\n'
    if [[ "$0" == */nightly/* || -n "${PROMOTED:-}" ]]; then
      cat <<'HELP'
Commands:
  --create  Create a project

Options:
  -v, --verbosity...
      --profile <NAME>
          --mentioned is part of the description
  -d <DIR>

Wallet options - remote:
      --tempo.pq-key <SIGNER>
  -a, --azure
HELP
    else
      printf 'Options:\n      --profile <PROFILE>\n      --verbosity\n      --removed\n'
    fi ;;
  *' --create --help') echo 'Create a project' ;;
  'index --help') echo 'Compute a slot' ;;
  *) exit 1 ;;
esac
EOF
chmod +x "$tmp/nightly/forge"
cp "$tmp/nightly/forge" "$tmp/stable/forge"

generate() {
  "$generator" --out-dir "$tmp/pages" --sidebar-file "$tmp/sidebar.ts" "$@" "$tmp/nightly/forge"
}

generate --stable-bin-dir "$tmp/stable"
grep -qxF ':::note[Generated CLI reference]' "$tmp/pages/forge.mdx"
grep -qF 'does not list `--global` for this command.' "$tmp/pages/forge.mdx"
grep -q 'Nightly only' "$tmp/pages/cache/build.mdx"
if grep -q 'Nightly-only options' "$tmp/pages/cache/build.mdx"; then
  echo 'A nightly-only command also received an option note' >&2
  exit 1
fi
grep -qxF ':::note[Nightly-only options]' "$tmp/pages/build.mdx"
grep -qF 'does not list `--azure`, `--tempo.pq-key`, `-d` for this command.' "$tmp/pages/build.mdx"
grep -qxF '      --tempo.pq-key <SIGNER>' "$tmp/pages/build.mdx"
# MDX parses bare angle brackets as tags. The terminal block must stay literal.
grep -qxF 'Read input with read value \<\<\< text' "$tmp/pages/build.mdx"
grep -qx '  Example: read value <<< text' "$tmp/pages/build.mdx"
if grep -q 'Nightly only' "$tmp/pages/build.mdx"; then
  echo 'A stable command was marked as nightly' >&2
  exit 1
fi

grep -qxF '## forge index' "$tmp/pages/index-cmd.mdx"
grep -qF '{ text: "forge index", link: "/reference/forge/index-cmd" }' "$tmp/sidebar.ts"
if [[ -e "$tmp/pages/index.mdx" ]]; then
  echo '`forge index` would be served at the URL of its folder' >&2
  exit 1
fi

PROMOTED=1 generate --stable-bin-dir "$tmp/stable"
grep -q "## forge cache build" "$tmp/pages/cache/build.mdx"
if grep -rFq ':::note[Nightly' "$tmp/pages"; then
  echo 'The nightly marker survived promotion to stable' >&2
  exit 1
fi

generate
if grep -rFq ':::note[Nightly' "$tmp/pages"; then
  echo 'A local build without a stable comparison added a marker' >&2
  exit 1
fi

if generate --stable-bin-dir "$tmp/missing" 2>/dev/null; then
  echo 'A missing stable binary should fail the comparison' >&2
  exit 1
fi
