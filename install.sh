set -euxo pipefail
LAZY_LOCKFILES_BACKUP_DIR=./lazy-lockfile-backups
NVIM_APPNAME="${NVIM_APPNAME:-nvim}"
NVIM_CONFIG_PATH=~/.config/$NVIM_APPNAME
USE_LOCKFILE=true

while [ "$#" -gt 0 ]; do
  case "$1" in
    --upgrade-plugins) USE_LOCKFILE=false; shift ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done

# Backup the old lockfile
mkdir -p $LAZY_LOCKFILES_BACKUP_DIR/$NVIM_APPNAME
if [ -f "$NVIM_CONFIG_PATH/lazy-lock.json" ]; then
  cp "$NVIM_CONFIG_PATH/lazy-lock.json" "$LAZY_LOCKFILES_BACKUP_DIR/$NVIM_APPNAME/lazy-lock.json.backup.$(date +%F_%R)"
fi

# Clear the nvim config directory
rm -rf $NVIM_CONFIG_PATH
mkdir $NVIM_CONFIG_PATH
cp -r nvim/* $NVIM_CONFIG_PATH

if [ "$USE_LOCKFILE" = true ]; then
  # Use the lockfile from the repo to pin plugin versions
  cp lazy-lock.json $NVIM_CONFIG_PATH/lazy-lock.json
  NVIM_APPNAME="$NVIM_APPNAME" nvim --headless "+Lazy! install" "+Lazy! restore" +qa
else
  # Install latest plugin versions
  NVIM_APPNAME="$NVIM_APPNAME" nvim --headless "+Lazy! install" +qa
fi

# Copy the new lockfile
cp $NVIM_CONFIG_PATH/lazy-lock.json .

# stow --restow --target=$NVIM_CONFIG_PATH/nvim nvim
