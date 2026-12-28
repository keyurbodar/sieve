#!/usr/bin/env sh
set -eu

REPO="${SIEVE_REPO:-keyurbodar/sieve}"
VERSION="${SIEVE_VERSION:-latest}"
INSTALL_DIR="${SIEVE_INSTALL_DIR:-$HOME/.local/bin}"
CONFIG_DIR="${SIEVE_CONFIG_DIR:-$HOME/.config/sieve}"

OS="$(uname -s)"
ARCH="$(uname -m)"

case "$OS" in
  Linux) OS_TAG="linux" ;;
  *)
    echo "Unsupported OS: $OS (prebuilt binaries currently support Linux x86_64)." >&2
    exit 1
    ;;
esac

case "$ARCH" in
  x86_64|amd64) ARCH_TAG="x86_64" ;;
  *)
    echo "Unsupported architecture: $ARCH (prebuilt binaries currently support Linux x86_64)." >&2
    exit 1
    ;;
esac

ASSET="sieve-${OS_TAG}-${ARCH_TAG}.tar.gz"
if [ "$VERSION" = "latest" ]; then
  BASE_URL="https://github.com/${REPO}/releases/latest/download"
else
  BASE_URL="https://github.com/${REPO}/releases/download/${VERSION}"
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Downloading ${ASSET} from ${REPO} (${VERSION})..."
curl -fsSL "${BASE_URL}/${ASSET}" -o "${TMP_DIR}/${ASSET}"
curl -fsSL "${BASE_URL}/SHA256SUMS.txt" -o "${TMP_DIR}/SHA256SUMS.txt"

if command -v sha256sum >/dev/null 2>&1; then
  (cd "$TMP_DIR" && grep " ${ASSET}\$" SHA256SUMS.txt | sha256sum -c - >/dev/null)
elif command -v shasum >/dev/null 2>&1; then
  (cd "$TMP_DIR" && grep " ${ASSET}\$" SHA256SUMS.txt | shasum -a 256 -c - >/dev/null)
fi

tar -xzf "${TMP_DIR}/${ASSET}" -C "$TMP_DIR"
mkdir -p "$INSTALL_DIR"
install -m 0755 "${TMP_DIR}/sieve" "${INSTALL_DIR}/sieve"

mkdir -p "$CONFIG_DIR/rules" "$CONFIG_DIR/scripts" "$CONFIG_DIR/entities" "$CONFIG_DIR/templates"

if [ ! -f "${CONFIG_DIR}/rules/lint.toml" ]; then
  cat > "${CONFIG_DIR}/rules/lint.toml" <<'EOF'
forbid_em_dash = true
max_length = 0
banned_substrings = [
  "game-changer",
  "game changer",
  "here's why",
  "let's dive in",
  "delve into",
]
banned_regexes = []
EOF
fi

if [ ! -f "${CONFIG_DIR}/sieve.toml" ]; then
  cat > "${CONFIG_DIR}/sieve.toml" <<'EOF'
lint_rules_file = "~/.config/sieve/rules/lint.toml"

[db]
driver = "sqlite"
path = "~/.local/share/sieve/sieve.db"
postgres_url_env = "SIEVE_DATABASE_URL"

[server]
http_listen = "127.0.0.1:8788"
api_token_env = "SIEVE_API_TOKEN"

[leech]
bin = "~/.local/bin/leech"
cookies_path = "~/.config/leech/cookies.toml"

[[pages]]
name = "main"
handle = "@yourpage"
tag = "main"
recap_window_hours = 24
bullet = "-"
min_followers = 500
spotlight_cooldown_days = 21

# Add your [[sources]] entries below (x_list, x_search, x_user, x_articles, rss, csv_sheet, git_repo).
EOF
fi

echo "Installed sieve to ${INSTALL_DIR}/sieve"
echo "Config directory: ${CONFIG_DIR}"
case ":$PATH:" in
  *":${INSTALL_DIR}:"*) ;;
  *)
    echo "Add ${INSTALL_DIR} to your PATH:"
    echo "  export PATH=\"${INSTALL_DIR}:\$PATH\""
    ;;
esac
echo "Run 'sieve doctor' to verify your setup."
