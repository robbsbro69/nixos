{pkgs, pkgs-unstable, ...}: {
  # System editor: neovim (above) + Zed (pkgs-unstable)
  home.packages = with pkgs; [
    clang-tools # clangd for C/C++
    pyright     # Python
    go          # Go toolchain
    gopls       # Go language server
    nil
    biome
    stylua
    neovim
    alejandra
    prettierd
    lua-language-server
    prettier
    pkgs-unstable.zed-editor # newer than stable's 1.25.x; binary is `zeditor`
  ];
}
