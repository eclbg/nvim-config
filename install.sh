NVIM_CONFIG_PATH=~/.config/nvim-lsp3
export NVIM_CONFIG_PATH

rm -rf $NVIM_CONFIG_PATH
mkdir $NVIM_CONFIG_PATH
cp -r nvim/* $NVIM_CONFIG_PATH

# stow --restow --target=$NVIM_CONFIG_PATH/nvim nvim
