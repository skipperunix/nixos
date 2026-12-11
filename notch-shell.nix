# Módulo de Home Manager del shell (notch + temas + capturas + portapapeles).
# Se importa desde tu home.nix:   imports = [ ./notch-shell.nix ];
#
# Los archivos del shell (quickshell/, hypr/, matugen/) NO se copian al /nix/store:
# ~/.config/<app> es un enlace directo a /etc/nixos/dotfiles/<app> (mkOutOfStoreSymlink).
# Así editas un .qml y Quickshell recarga en caliente, sin `nixos-rebuild`.
{ config, pkgs, lib, ... }:
let
  # Ruta ABSOLUTA a tus dotfiles (mkOutOfStoreSymlink pide un string, no ./ruta).
  dots = "/etc/nixos/dotfiles";
  link = config.lib.file.mkOutOfStoreSymlink;
in
{
  # ── enlaces a los dotfiles ───────────────────────────────────────────────
  xdg.configFile."quickshell".source = lib.mkForce (link "${dots}/quickshell");
  xdg.configFile."hypr".source       = lib.mkForce (link "${dots}/hypr");
  xdg.configFile."matugen".source    = lib.mkForce (link "${dots}/matugen");

  # ── paquetes ─────────────────────────────────────────────────────────────
  # (quickshell y localsend ya están en tu home.nix)
  home.packages = with pkgs; [
    # temas
    matugen              # solo para el tema dinámico "material-you"
    jq                   # lo usa apply_theme.sh
    # fondos
    awww                 # antes swww: daemon + cliente de fondos animados
    # capturas
    grim slurp satty
    # portapapeles
    wl-clipboard cliphist
    # centro de control / energía
    brightnessctl libnotify hyprlock
    # luz nocturna y capturas de ventana
    hyprsunset
    # wayfreeze     # opcional: congela la pantalla mientras eliges región (screenshot.sh lo usa si existe)
  ];

  # Carpeta de ajustes del shell (Settings.qml escribe aquí ~/.local/state/shell/settings.json)
  home.activation.shellStateDir = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/.local/state/shell" "$HOME/.cache/shell"
  '';

  # ── kitty: transparencia FIJA, independiente del tema ────────────────────
  # Los colores los pone ~/.config/kitty/shell-colors.conf (lo genera apply_theme.sh);
  # esa plantilla NO toca la opacidad. Para cambiarla, edita solo este número.
  programs.kitty = {
    enable = true;
    themeFile = lib.mkForce null;                 # ya no uses themeFile = "Matrix"
    settings = {
      background_opacity = lib.mkForce "0.85";
      dynamic_background_opacity = "yes";         # permite cambiarla en vivo (ctrl+shift+a, m / l)
    };
    extraConfig = ''
      globinclude shell-colors.conf
      globinclude shell-font.conf
    '';
  };

  # ── GTK3 / GTK4 / iconos ─────────────────────────────────────────────────
  # adw-gtk3 hace que GTK3 entienda los mismos @define-color que libadwaita (GTK4),
  # así UNA sola plantilla (gtk.css) pinta las dos versiones.
  gtk = {
    enable = true;
    theme = {
      name = "adw-gtk3-dark";                      # apply_theme.sh alterna con "adw-gtk3" en temas claros
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "Shell-Papirus";                      # lo genera scripts/recolor_icons.sh en ~/.local/share/icons
      package = pkgs.papirus-icon-theme;           # base sobre la que hereda
    };
    gtk3.extraCss = "@import 'colors.css';";
    gtk4.extraCss = "@import 'colors.css';";
  };
}
