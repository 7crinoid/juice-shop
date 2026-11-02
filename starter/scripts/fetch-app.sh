#!/usr/bin/env bash
# Vendor the reference application (OWASP Juice Shop) into app/.
#
# The version is pinned twice: by release tag (readable) and by commit SHA
# (immutable). The script fetches the commit by its SHA, then checks that the
# upstream tag still points to it: a tag can be moved, a commit SHA cannot.
#
# Juice Shop does not commit a lockfile (package-lock=false in its .npmrc).
# The script generates app/package-lock.json (no install script is run) so
# that SCA tools and Dependabot see exact versions, and builds are reproducible.
#
# Usage, from the repository root:  ./scripts/fetch-app.sh
# Then review and commit app/. Use --force: app/.gitignore (upstream) ignores
# package-lock.json and some files that upstream commits anyway.
#   git add --force app && git commit -m "Vendor Juice Shop v20.3.0"
set -euo pipefail

JUICE_SHOP_REPO="https://github.com/juice-shop/juice-shop.git"
JUICE_SHOP_VERSION="v20.3.0"
JUICE_SHOP_COMMIT="f189f521266f42c6bd05884468292000cee852ed"
NODE_IMAGE="node:24"   # only used when npm is not installed locally
DEST="app"

cd "$(dirname "$0")/.."

if [ -e "$DEST" ]; then
  echo "error: $DEST/ already exists. Remove it first to fetch another version." >&2
  exit 1
fi

# 1. The upstream tag must still point to the pinned commit
#    (annotated tag: the "^{}" line gives the commit it points to)
refs="$(git ls-remote "$JUICE_SHOP_REPO" "refs/tags/${JUICE_SHOP_VERSION}" "refs/tags/${JUICE_SHOP_VERSION}^{}")"
tag_commit="$(printf '%s\n' "$refs" | awk '/\^\{\}$/ {print $1}')"
if [ -z "$tag_commit" ]; then
  tag_commit="$(printf '%s\n' "$refs" | awk 'NR == 1 {print $1}')"
fi
if [ "$tag_commit" != "$JUICE_SHOP_COMMIT" ]; then
  echo "error: tag $JUICE_SHOP_VERSION points to '${tag_commit:-nothing}', expected $JUICE_SHOP_COMMIT" >&2
  exit 1
fi

# 2. Fetch exactly that commit, without history
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
git -C "$tmp" init --quiet src
git -C "$tmp/src" fetch --quiet --depth 1 "$JUICE_SHOP_REPO" "$JUICE_SHOP_COMMIT"
git -C "$tmp/src" -c advice.detachedHead=false checkout --quiet FETCH_HEAD
actual="$(git -C "$tmp/src" rev-parse HEAD)"
if [ "$actual" != "$JUICE_SHOP_COMMIT" ]; then
  echo "error: fetched $actual, expected $JUICE_SHOP_COMMIT" >&2
  exit 1
fi
rm -rf "$tmp/src/.git"

# 3. Generate the lockfile (resolution only: --ignore-scripts, nothing is built)
printf '# package-lock=false removed by scripts/fetch-app.sh: the lockfile is committed\n' > "$tmp/src/.npmrc"
npm_args=(install --package-lock-only --ignore-scripts --no-audit --no-fund)
if command -v npm > /dev/null; then
  (cd "$tmp/src" && npm "${npm_args[@]}")
else
  docker run --rm -v "$tmp/src:/app" -w /app "$NODE_IMAGE" npm "${npm_args[@]}"
fi

mv "$tmp/src" "$DEST"
cat > "$DEST/VENDORED.md" <<EOF
# Vendored code

OWASP Juice Shop ${JUICE_SHOP_VERSION}, commit ${JUICE_SHOP_COMMIT},
fetched by scripts/fetch-app.sh from ${JUICE_SHOP_REPO}.

Local changes: package-lock.json generated, package-lock=false removed from .npmrc.
EOF
echo "Juice Shop ${JUICE_SHOP_VERSION} (${JUICE_SHOP_COMMIT}) vendored in ${DEST}/"
echo "Next: git add --force ${DEST} && git commit -m \"Vendor Juice Shop ${JUICE_SHOP_VERSION}\""
