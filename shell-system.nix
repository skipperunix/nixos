# Ajustes de SISTEMA que necesita el shell.
# Se importa desde configuration.nix:
#   imports = [ ./hardware-configuration.nix ./shell-system.nix ];
{ pkgs, lib, ... }:
let
  # Añade un paquete solo si existe en tu nixpkgs; si falta, avisa en el rebuild en vez de romperlo.
  # Se indica la ruta del atributo:  opt [ "maple-mono" "NF-unhinted" ]  ==  pkgs.maple-mono.NF-unhinted
  opt = path:
    if lib.hasAttrByPath path pkgs
    then [ (lib.getAttrFromPath path pkgs) ]
    else lib.warn "shell-system.nix: no existe pkgs.${lib.concatStringsSep "." path} en tu nixpkgs (se omite)" [ ];
in
{
  # Fuentes del selector (SUPER + F). Se SUMAN a las de configuration.nix (jetbrains-mono).
  #   Monocraft · Maple Mono NF · Adwaita Sans / Adwaita Mono · Google Sans Flex
  fonts.packages =
       opt [ "monocraft" ]                        # familia: "Monocraft"
    ++ opt [ "maple-mono" "NF-unhinted" ]         # familia: "Maple Mono NF"
    ++ opt [ "adwaita-fonts" ]                    # "Adwaita Sans" y "Adwaita Mono"
    ++ opt [ "google-sans-flex" ]                 # "Google Sans Flex" (variable)
    ++ opt [ "nerd-fonts" "symbols-only" ];       # iconos de respaldo para fuentes sin glifos Nerd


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
