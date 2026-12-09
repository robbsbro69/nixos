{pkgs, pkgs-unstable, ...}: {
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
    arduino-ide
    pkgs-unstable.zed-editor # newer than stable's 1.25.x; binary is `zeditor`
  ];

  programs.vscode = {
    enable = true;
    package = pkgs.vscode;
    profiles.default = {
      extensions = with pkgs.vscode-extensions; [
        rust-lang.rust-analyzer
      ];
    };
  };
}
