set -x
LAZY_LOCKFILES_BACKUP_DIR=./lazy-lockfile-backups
NVIM_APPNAME=nvim
NVIM_CONFIG_PATH=~/.config/$NVIM_APPNAME

# Backup the old lockfile
mkdir -p $LAZY_LOCKFILES_BACKUP_DIR/$NVIM_APPNAME
cp $NVIM_CONFIG_PATH/lazy-lock.json "$LAZY_LOCKFILES_BACKUP_DIR/$NVIM_APPNAME/lazy-lock.json.backup.$(date +%F_%R)"

# Clear the nvim config directory
rm -rf $NVIM_CONFIG_PATH
mkdir $NVIM_CONFIG_PATH
cp -r nvim/* $NVIM_CONFIG_PATH

# Install new plugins
nvim --headless "+Lazy! install" +qa

# Copy the new lockfile
cp $NVIM_CONFIG_PATH/lazy-lock.json .

# stow --restow --target=$NVIM_CONFIG_PATH/nvim nvim
