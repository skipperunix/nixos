{ config, pkgs, ... }:
{
  imports = [ ./notch-shell.nix ./spicetify.nix];
  home.username = "andyz07";
  home.homeDirectory = "/home/andyz07";
  home.stateVersion = "26.05";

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
    telegram-desktop
    prismlauncher
    heroic
    opencode-desktop
    vesktop
    zathura
    proton-vpn

    # Personalización y audio CLI
    rofi
    cava
    cliamp

    #Aplicaiones de terminal
    fastfetch
    opencode
    btop
    emacs
    neovim
    herdr
    peaclock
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

  # 5. NEOVIM / VIM
  home.file.".vimrc".source = ./dotfiles/vim/.vimrc;
  home.file.".vim/colors".source = ./dotfiles/vim/colors;

  #6. Hypr
  xdg.configFile."hypr".source = ./dotfiles/hypr;

  #7. Quickshell
  xdg.configFile."quickshell".source = ./dotfiles/quickshell;

  #8. Cursor: Bibata Modern Ice
  home.pointerCursor = {
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 24;
    x11.enable = true;
  };

programs.librewolf = {
    enable = true;
    profiles.default = {
      id = 0;
      isDefault = true;

      settings = {
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        "extensions.activeThemeID" = "default-theme@mozilla.org";

        "privacy.resistFingerprinting" = false;
        "privacy.fingerprintingProtection" = true;
        "privacy.fingerprintingProtection.overrides" = "+AllTargets,-CSSPrefersColorScheme";
      };

      userChrome = ''
        /* claro por defecto, negro en modo oscuro */
        :root {
          --mi-fondo: #ffffff;
          --mi-campo: #f0f0f0;
          --mi-texto: #111111;
          --radio: 10px;
        }
        @media (prefers-color-scheme: dark) {
          :root {
            --mi-fondo: #0c0c0c;
            --mi-campo: #151515;
            --mi-texto: #e6e6e6;
          }
        }

        :root {
          --lwt-accent-color: var(--mi-fondo) !important;
          --toolbox-bgcolor: var(--mi-fondo) !important;
          --toolbox-bgcolor-inactive: var(--mi-fondo) !important;
          --toolbar-bgcolor: var(--mi-fondo) !important;
          --toolbar-color: var(--mi-texto) !important;
          --toolbar-field-background-color: var(--mi-campo) !important;
          --toolbar-field-focus-background-color: var(--mi-campo) !important;
          --toolbar-field-color: var(--mi-texto) !important;
          --sidebar-background-color: var(--mi-fondo) !important;
          --arrowpanel-background: var(--mi-campo) !important;
          --arrowpanel-color: var(--mi-texto) !important;
          --chrome-content-separator-color: transparent !important;

          /* bordes redondeados */
          --toolbarbutton-border-radius: var(--radio) !important;
          --tab-border-radius: var(--radio) !important;
          --arrowpanel-border-radius: var(--radio) !important;
        }

        #navigator-toolbox, #nav-bar, #PersonalToolbar,
        #browser, #sidebar-box {
          background: var(--mi-fondo) !important;
          color: var(--mi-texto) !important;
          border: none !important;
        }

        #urlbar-background, .urlbar-background, #searchbar {
          background: var(--mi-campo) !important;
          border-radius: var(--radio) !important;
        }

        /* la página queda como una tarjeta redondeada */
        #tabbrowser-tabbox {
          margin: 0 6px 6px 6px !important;
          border-radius: 12px !important;
          overflow: clip !important;
        }

        #TabsToolbar { visibility: collapse !important; }
        #sidebar-panel-header, #sidebar-header { display: none !important; }
        #sidebar-box { padding-inline-start: 0 !important; }
      '';

      userContent = ''
        /* solo páginas internas, para no romper sitios web */
        @-moz-document url("about:home"), url("about:newtab"), url("about:blank"),
                       url("about:privatebrowsing"), url-prefix("about:preferences") {
          :root {
            --fondo: #ffffff;
          }
          @media (prefers-color-scheme: dark) {
            :root { --fondo: #0c0c0c; }
          }
          :root {
            --newtab-background-color: var(--fondo) !important;
            --in-content-page-background: var(--fondo) !important;
          }
          body { background-color: var(--fondo) !important; }
        }
      '';
    };
  };
}

