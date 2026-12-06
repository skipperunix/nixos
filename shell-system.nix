# Ajustes de SISTEMA que necesita el shell.
# Se importa desde configuration.nix:
#   imports = [ ./hardware-configuration.nix ./shell-system.nix ];
{ ... }:
{
  programs.dconf.enable = true;             # sin esto `gsettings set …` (modo claro/oscuro, iconos) no hace nada
  services.upower.enable = true;            # batería en el centro de control
  security.pam.services.hyprlock = {};      # sin esto hyprlock no puede desbloquear la sesión

  # LocalSend: abre el puerto 53317 (TCP/UDP) para que otros dispositivos te encuentren
  programs.localsend = {
    enable = true;
    openFirewall = true;
  };

  # Si ya existe ~/.config/hypr (o quickshell/matugen) como carpeta real, Home Manager
  # la renombra a *.bak en vez de abortar la reconstrucción.
  home-manager.backupFileExtension = "bak";
}
