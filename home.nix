{ config, pkgs, ... }:
{
  imports = [ ./notch-shell.nix];
  home.username = "andyz07";
  home.homeDirectory = "/home/andyz07";
  home.stateVersion = "26.05";

  #nixpkgs.config.allowUnfree = true;

  home.packages = with pkgs; [
    # Desarrollo / Herramientas CLI
    cargo
    unzip
    stow
    rclone
    quickshell
    awww
    matugen
    sassc
    ranger

    # Aplicaciones GUI
    obsidian
    vscodium
    librewolf
    qbittorrent
    gparted
    vlc
    mpv
    thunar

    # Personalización y audio CLI
    rofi
    cava
    cliamp
    spicetify-cli

    #Aplicaiones de terminal
    fastfetch
    btop
  ];

  # 1. ZSH
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history = {
      size = 10000;
      path = "$HOME/.zsh_history";
      save = 10000;
      append = true;
    };
    initContent = ''
      # Color de la sugerencia automática
      ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#4a555b"
      PROMPT='%F{#7EBAE4} %n@%m %F{#5277C3}%~ %F{#7EBAE4}❯ %f '
    '';
  };

  # 2. KITTY
  programs.kitty = {
    enable = true;
    font = {
      name = "JetBrainsMono Nerd Font";
      size = 11;
    };
    settings = {
      background_opacity = "0.9";
      confirm_os_window_close = 0;
    };
  };

  # 3. BTOP
  xdg.configFile."btop/btop.conf".source = ./dotfiles/btop/btop.conf;

  # 4. FASTFETCH
  xdg.configFile."fastfetch/config.jsonc".source = ./dotfiles/fastfetch/config.jsonc;

  # 5. NEOVIM / VIM (con esquema de colores)
  home.file.".vimrc".source = ./dotfiles/vim/.vimrc;
  home.file.".vim/colors".source = ./dotfiles/vim/colors;

  #6. Hypr
  xdg.configFile."hypr".source = ./dotfiles/hypr;

  #7. Quickshell
  xdg.configFile."quickshell".source = ./dotfiles/quickshell;
}

