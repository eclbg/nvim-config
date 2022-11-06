NVIM_CONFIG_PATH=~/.config/nvim-wip
export NVIM_CONFIG_PATH

rm -rf $NVIM_CONFIG_PATH

mkdir -p $NVIM_CONFIG_PATH/share
mkdir -p $NVIM_CONFIG_PATH/share/nvim/session
mkdir -p $NVIM_CONFIG_PATH/nvim

stow --restow --target=$NVIM_CONFIG_PATH/nvim nvim

alias viwip="XDG_DATA_HOME=$NVIM_CONFIG_PATH/share XDG_CACHE_HOME=$NVIM_CONFIG_PATH XDG_CONFIG_HOME=$NVIM_CONFIG_PATH nvim"
