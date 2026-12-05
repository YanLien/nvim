#!/bin/sh
set -eu

repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
data_dir=${XDG_DATA_HOME:-"$HOME/.local/share"}/${NVIM_APPNAME:-nvim}
plugin_dir=$data_dir/lazy
lazy_dir=${LAZY:-"$plugin_dir/lazy.nvim"}
if [ ! -f "$lazy_dir/lua/lazy/init.lua" ] || [ ! -d "$plugin_dir/LazyVim" ]; then
  printf 'Install the plugins in Neovim before running this check. Looked in %s\n' "$plugin_dir" >&2
  exit 1
fi
plugin_dir=$(CDPATH= cd -- "$plugin_dir" && pwd -P)
lazy_dir=$(CDPATH= cd -- "$lazy_dir" && pwd -P)

check_dir=$(mktemp -d "${TMPDIR:-/tmp}/nvim-config-check.XXXXXX")
trap 'rm -rf -- "$check_dir"' EXIT
trap 'exit 1' HUP INT TERM

export XDG_CONFIG_HOME="$check_dir/config"
export XDG_DATA_HOME="$check_dir/data"
export XDG_STATE_HOME="$check_dir/state"
export XDG_CACHE_HOME="$check_dir/cache"
export NVIM_LOG_FILE="$check_dir/nvim.log"
export NVIM_APPNAME=nvim
export LAZY="$lazy_dir"
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR

mkdir -p "$XDG_CONFIG_HOME/nvim" "$XDG_DATA_HOME/nvim" "$check_dir/bin"
cp "$repo/init.lua" "$repo/lazyvim.json" "$repo/lazy-lock.json" "$XDG_CONFIG_HOME/nvim/"
ln -s "$repo/lua" "$repo/plugin" "$XDG_CONFIG_HOME/nvim/"
ln -s "$plugin_dir" "$XDG_DATA_HOME/nvim/lazy"

cat > "$check_dir/bin/codex" <<'SH'
#!/bin/sh
while IFS= read -r line; do
  :
done
SH
chmod +x "$check_dir/bin/codex"
export PATH="$check_dir/bin:$PATH"

cd "$check_dir"
nvim --headless -n -i NONE -u "$repo/scripts/check.lua" </dev/null
