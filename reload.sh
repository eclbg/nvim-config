NVIM_CONFIG_PATH=~/.config/nvim-wip

stow --restow --target=$NVIM_CONFIG_PATH/nvim nvim

alias viwip="XDG_DATA_HOME=$NVIM_CONFIG_PATH/share XDG_CACHE_HOME=$NVIM_CONFIG_PATH XDG_CONFIG_HOME=$NVIM_CONFIG_PATH nvim"
