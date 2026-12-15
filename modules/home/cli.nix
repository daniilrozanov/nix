{
  config,
  lib,
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    fastfetch
    tree
    htop
    cloc
    jq
    ripgrep
    fzf
    nnn
    direnv
    nix-direnv
    bc
    nixd
    nixfmt
    tshark
    termshark
    pandoc
    opencode
    p7zip

    # ai
    # kilocode-cli # broken
    qwen-code
    opencode
    deepseek-harness
    # claude-code
    # claude-code-router
    # claude-agent-acp
    # claude-mergetool
  ];
  home.shell.enableShellIntegration = true;
  home.shellAliases = {
    ls = "ls --color=auto";
    ll = "ls -lh --color=auto";
    la = "ls -lah --color=auto";
    v = "nvim";
    c = "clear";
    df = "df -h";
    du = "du -h";
    "cd.." = "cd ..";
    ".." = "cd ..";
    "..." = "cd ../..";
    md = "mkdir -pv";
    path = "echo -e \${PATH//:/\\\\n}";
    rm = "rm --preserve-root";
    origsh = "ssh localhost";
    tree = "tree -C";

    # TODO: this should be for nixos only
    nis = "sudo nixos-rebuild switch --flake .";
    hms = "home-manager switch --flake .";

  };
  home.sessionVariables = {
    VISUAL = "neovide";
    EDITOR = "nvim";
    FCEDIT = "nvim";
  };
  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  programs.bash = {
    enable = true;
    historyControl = [
      "ignoreboth"
      "erasedups"
    ];
    historySize = 10000;
    initExtra = ''
      if [ -f ~/.bashrc.local ]; then
          . ~/.bashrc.local
      fi
    '';
  };

  programs.zsh = {
    enable = true;
  };

  programs.neovim = {
    enable = true;
    sideloadInitLua = true;
    extraPackages = with pkgs; [
      vscode-langservers-extracted
      prettier
    ];
    plugins = with pkgs.vimPlugins; [
      nvim-autopairs
      nvim-bqf
      luasnip
      friendly-snippets
      nvim-cmp
      cmp-buffer
      cmp-path
      # cmp_luasnip
      lspkind-nvim
      cmp-nvim-lsp
      oil-nvim
      todo-comments-nvim
      conform-nvim
      gitsigns-nvim
      lazydev-nvim
      leap-nvim
      lualine-nvim
      nvim-web-devicons
      mini-nvim
      substitute-nvim
      nvim-surround
      # text-case-nvim # Why is this has unfree license??
      toggleterm-nvim
      which-key-nvim
      plenary-nvim
      telescope-nvim
      telescope-fzf-native-nvim
      telescope-ui-select-nvim
      diffview-nvim
      diffs-nvim
      neogit
      render-markdown-nvim
      orgmode
      org-roam-nvim

      # theme
      vscode-nvim
      kanagawa-nvim
      koda-nvim

      (nvim-treesitter.withPlugins (p: [
        p.nix
        p.c
        p.cpp
        p.slang
        p.bash
        p.hyprlang
        p.asm
        p.lua
        p.luadoc
        p.fennel
        p.vim
        p.vimdoc
        p.diff
        p.gitcommit
        p.json
        p.json5
        p.yaml
        p.toml
        p.xml
        p.html
        p.css
        p.markdown
        p.markdown_inline
        p.latex
        p.make
        p.cmake
        p.meson
        p.query
        p.http
        p.doxygen
      ]))
    ];
  };

  programs.direnv = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  home.file.".config/nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nix/dotfiles/nvim";

  home.file.".config/opencode/opencode.jsonc".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nix/dotfiles/opencode/opencode.jsonc";
}
