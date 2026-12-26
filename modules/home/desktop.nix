{
  config,
  lib,
  pkgs,
  ...
}:
let
  translationModel = pkgs.fetchurl {
    name = "Qwen3-1.7B-Q4_K_M.gguf";
    url = "https://huggingface.co/unsloth/Qwen3-1.7B-GGUF/resolve/d7f544eead698dbd1f15126ef60b45a1e1933222/Qwen3-1.7B-Q4_K_M.gguf";
    hash = "sha256-sTmUnFvXSTetjtjIzz2f+x6ZyGbIIyBNxCwNkfoYGJc=";
  };
  translationSetup = pkgs.writeShellApplication {
    name = "handy-translation-setup";
    runtimeInputs = [
      pkgs.handy
      pkgs.python3
      pkgs.procps
    ];
    text = ''
      python3 ${../../dotfiles/handy/configure.py} ${../../dotfiles/handy/settings.json}
    '';
  };
in
{
  options.desktop.enable = lib.mkEnableOption "Enable desktop environment";

  config = lib.mkIf config.desktop.enable {
    home.packages = with pkgs; [
      firefox
      librewolf
      chromium
      thunar
      # calibre # failed to build!!
      telegram-desktop
      libreoffice
      alacritty
      handy
      llama-cpp
      translationSetup
      rssguard

      # Graphic viewers
      imv
      mpv
      vlc
      img

      keepassxc
      thunderbird
      plantuml
      pavucontrol
      zathura
      transmission_4-gtk
      playerctl

      # Music Players
      cantata
      euphonica
      mpc

      gimp
      darktable
      pinentry-all
      gnupg
      w3m
      gparted-full

      # Music

      # DAWs
      lmms
      ardour
      # bitwig-studio # unfree and not in aarch64-linux
      reaper # unfree
      reaper-reapack-extension
      reaper-sws-extension

      qjackctl
      qpwgraph
      friture
      audacity
      musescore
      neothesia
      carla
      qsynth
      metronome
      # cadence # TODO: not in nispkgs as well as many kx.studio programs

      # VST
      cardinal
      zynaddsubfx
      helm
      dexed
      surge-xt
      zam-plugins
      tap-plugins
      # x42-plugins # not in aarch64-linux
      zita-at1
      sfizz-ui

      # vital # unfree and not in aarch64-linux
      # odin2 # not in aarch64-linux
      lsp-plugins
      # airwave # not in aarch64-linux
      # surge # not in aarch64-linux
      # polyphone # it is broken, do something with that

      # cursor themes
      bibata-cursors

      # Rofi plugins
      rofimoji
      rofi-power-menu
      rofi-calc
      rofi-file-browser

      # Editors
      neovide
      emacs-pgtk

      # AI
      opencode-desktop
      codex
      pi-acp

      # WM
      hyprshot
      libnotify
      wl-clipboard
      wtype
      rofi
      awww
      quickshell
      jq
      grimblast
      hyprpolkitagent # may be outdated soon
      hyprpaper
      hypridle
      hyprlock
      hyprcursor
      xlsclients
    ];

    programs.htop = {
      enable = true;
      settings = {
        tree_view = 1;
      };
    };

    programs.kitty = {
      enable = true;
      settings = {
        confirm_os_window_close = -1;
        background_opacity = 0.8;
      };
    };

    programs.ghostty = {
      enable = true;
    };

    home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 20;
    };

    services.udiskie = {
      enable = true;
      settings = {
        program_options = {
          file_manager = "${pkgs.nemo-with-extensions}/bin/nemo";
        };
      };
    };

    services.mpd = {
      enable = true;
    };

    services.mpdris2 = {
      enable = true;
    };

    services.ssh-agent.enable = true;

    home.activation.handyTranslation = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      # Hacky method crafted by an AI: merge declarative preferences into Handy's mutable settings.
      run ${translationSetup}/bin/handy-translation-setup
    '';

    systemd.user.services.handy-translation = {
      Unit = {
        Description = "Local English translation for Handy (llama.cpp)";
        StartLimitIntervalSec = 60;
        StartLimitBurst = 3;
      };
      Service = {
        ExecStart = lib.escapeShellArgs [
          "${pkgs.llama-cpp}/bin/llama-server"
          "--model"
          "${translationModel}"
          "--alias"
          "handy-english"
          "--host"
          "127.0.0.1"
          "--port"
          "11434"
          "--ctx-size"
          "4096"
          "--parallel"
          "1"
          "--n-gpu-layers"
          "0"
          # Keep weights file-backed so the kernel can reclaim them while Handy is loaded.
          "--load-mode"
          "mmap"
          "--no-repack"
          "--ubatch-size"
          "128"
          "--cache-type-k"
          "q8_0"
          "--cache-type-v"
          "q8_0"
          "--cache-ram"
          "0"
          "--temp"
          "0"
          "--reasoning"
          "off"
          "--sleep-idle-seconds"
          "600"
          "--no-webui"
        ];
        Restart = "on-failure";
        RestartSec = 3;
      };
      Install.WantedBy = [ "default.target" ];
    };

    services.gpg-agent = {
      enable = true;
      pinentry.package = pkgs.pinentry-curses;
    };

    xdg = {
      userDirs = {
        enable = true;
        createDirectories = true;
      };
    };

    gtk = {
      enable = true;
      colorScheme = "dark";
      cursorTheme = {
        package = pkgs.bibata-cursors;
        name = "Bibata-Modern-Classic";
        size = 20;
      };
      iconTheme = {
        package = pkgs.papirus-icon-theme;
        name = "Papirus-Dark";
      };
      theme = {
        package = pkgs.orchis-theme;
        name = "Orchis-Dark";
      };
      gtk3.extraConfig = {
        "gtk-cursor-theme-name" = "Bibata-Modern-Classic";
      };
      gtk4.extraConfig = {
        Settings = ''
          gtk-cursor-theme-name=Bibata-Modern-Classic
        '';
      };
    };

    home.file.".config/hypr".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nix/dotfiles/hypr";
    home.file.".config/quickshell".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nix/dotfiles/quickshell";
    home.file.".config/rofi".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nix/dotfiles/rofi";
    home.file.".config/nvim".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nix/dotfiles/nvim";
    home.file.".config/mpd".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nix/dotfiles/mpd";

    home.file.".vst".source = "${config.home.path}/lib/vst";
    home.file.".lv2".source = "${config.home.path}/lib/lv2";
    home.file.".clap".source = "${config.home.path}/lib/clap";

    wayland.windowManager.hyprland.systemd.enable = false;
  };
}
