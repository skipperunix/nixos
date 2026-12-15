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

  # ── fuentes que no están en nixpkgs ───────────────────────────────────────
  # SF Mono Nerd Font (epk): Apple SF Mono parcheada con Nerd Fonts. Familia: "SFMono Nerd Font".
  # Ojo: SF Mono es de Apple y el repo de epk dice "personal use only"; úsala solo en tu equipo.
  # Se baja cada .otf por separado (commit fijado, hash por archivo) en vez del tarball completo.
  sfMonoRev = "ebd4255167f1b9105cfdf5694ea9a474f08a51c3";
  sfMonoFiles = [
    { w = "Bold Italic";     hash = "sha256-IH2tYhx1NqthvPSQIqZ7AI8/MBvvFUAYxaoCzOhM8bk="; }
    { w = "Bold";            hash = "sha256-u3zf3Z3i0HRtngR+0ZP0oEa3BT0wchlXrik3GWd3JrQ="; }
    { w = "Heavy Italic";    hash = "sha256-dxUnml7BUTHROhe6iSOpcYg3HzYxLcOW4rA/ajvs6b8="; }
    { w = "Heavy";           hash = "sha256-m4zwcch2yXZs5F6gcA16fhtaL+8fajylKp2eeLSvQXk="; }
    { w = "Light Italic";    hash = "sha256-nPbKJ6Jx1GaXMXD8RvBYqMRNz/kTQs4PgblkiCa5PpU="; }
    { w = "Light";           hash = "sha256-k93VOXNxRsFXKyGVdY2Zc+O4w4jcMiipUP9vSuz+8xg="; }
    { w = "Medium Italic";   hash = "sha256-ufqPxaqAL6dY8Ow87ehczGuXn63QrHlDQhdnWDmqe6I="; }
    { w = "Medium";          hash = "sha256-oDo0Pbnt9BwmHrlreBGDT2vf7sSBMpuudFx0PVJLIUI="; }
    { w = "Regular Italic";  hash = "sha256-2osSQClg3bZEHvonk59vByDJCO6DKAhTdfE3p8WYCig="; }
    { w = "Regular";         hash = "sha256-ykOPchN0xR5yWQ1Z5dCNCgi4VpAJ8n7tWoyBiqHCEAA="; }
    { w = "Semibold Italic"; hash = "sha256-IkR0WJv8uZ5B0p7xzn/8aXofugetv99mUQX2ym8WDxM="; }
    { w = "Semibold";        hash = "sha256-/RSi8wx8RgODjDKwAGUyo/9Kk1qpHOidVHidrqPZ3p4="; }
  ];
  sfMonoNerd = pkgs.runCommand "sf-mono-nerd-font" { } ''
    mkdir -p $out/share/fonts/opentype
    ${lib.concatMapStringsSep "\n" (f: ''
      cp ${pkgs.fetchurl {
        name = "SFMono-${lib.replaceStrings [ " " ] [ "-" ] f.w}.otf";
        url = "https://raw.githubusercontent.com/epk/SF-Mono-Nerd-Font/${sfMonoRev}/"
            + lib.escapeURL "SFMono ${f.w} Nerd Font Complete.otf";
        hash = f.hash;
      }} "$out/share/fonts/opentype/SFMono-${lib.replaceStrings [ " " ] [ "-" ] f.w}.otf"
    '') sfMonoFiles}
  '';

  # Jacquard 24 (Google Fonts, OFL). Familia: "Jacquard 24".
  jacquard24 = pkgs.stdenvNoCC.mkDerivation {
    pname = "jacquard24";
    version = "2024-03-15";
    src = pkgs.fetchurl {
      url = "https://raw.githubusercontent.com/google/fonts/2796410152d4f9524b68ed46e69c1b60f8e0f7c3/ofl/jacquard24/Jacquard24-Regular.ttf";
      hash = "sha256-jlsb24tgh9YXXx2e3SY044sQ+xCcCVXCStVScqhm7Uk=";
    };
    dontUnpack = true;
    installPhase = ''
      install -Dm444 $src $out/share/fonts/truetype/Jacquard24-Regular.ttf
    '';
  };

  # Fuentes sueltas que tú pones en dotfiles/fonts/ (.otf / .ttf): Pixelcastle, SF Pro Nerd, etc.
  # Si la carpeta no existe o está vacía simplemente no se instala nada.
  localFontsDir = ./dotfiles/fonts;
  localFonts =
    if builtins.pathExists localFontsDir then [
      (pkgs.runCommand "local-fonts" { } ''
        mkdir -p $out/share/fonts/truetype
        find ${localFontsDir} -type f \( -iname '*.otf' -o -iname '*.ttf' \) \
          -exec cp {} $out/share/fonts/truetype/ \;
      '')
    ] else [ ];
in
{
  # Fuentes del selector (SUPER + F). Se SUMAN a las de configuration.nix (jetbrains-mono).
  #   Monocraft · Maple Mono NF · Adwaita Sans / Adwaita Mono · Google Sans Flex
  #   SF Mono Nerd · Jacquard 24 · (dotfiles/fonts: Pixelcastle, SF Pro Nerd)
  fonts.packages =
       opt [ "monocraft" ]                        # familia: "Monocraft"
    ++ opt [ "maple-mono" "NF-unhinted" ]         # familia: "Maple Mono NF"
    ++ opt [ "adwaita-fonts" ]                    # "Adwaita Sans" y "Adwaita Mono"
    ++ opt [ "google-sans-flex" ]                 # "Google Sans Flex" (variable)
    ++ opt [ "nerd-fonts" "symbols-only" ]        # iconos de respaldo para fuentes sin glifos Nerd
    ++ [ sfMonoNerd jacquard24 ]
    ++ localFonts;


  programs.dconf.enable = true;             # sin esto `gsettings set …` (modo claro/oscuro, iconos) no hace nada
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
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
