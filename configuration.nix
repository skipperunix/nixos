{ config, pkgs, ... }:

{
  imports =
    [
      ./hardware-configuration.nix
      ./shell-system.nix
      #<home-manager/nixos>
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
  networking.firewall.checkReversePath = "loose"; #Para proton vpn

  # Set your time zone.
  time.timeZone = "America/Mexico_City";

  # Select internationalisation properties.
  i18n.defaultLocale = "es_MX.UTF-8";

  services.xserver.enable = true;
  #services.xserver.displayManager.lightdm.enable = true;
  services.xserver.displayManager.gdm.enable = true;
  services.xserver.desktopManager.xfce.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    # jack.enable = true;
  };
  hardware.bluetooth.enable = true;

  programs.zsh.enable = true;
  environment.shells = [pkgs.zsh];

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."andyz07" = {
    isNormalUser = true;
    shell = pkgs.zsh;
    description = "andyz07";
    extraGroups = [ "networkmanager" "wheel" ];
  };

  # Integración de Home Manager
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.users."andyz07" = import ./home.nix;

  # List packages
  environment.systemPackages = with pkgs; [
	vim
	nano
	git
	wget
	zsh
  wayland
  qt6.qtwayland
  ffmpeg
   ];

  fonts.packages = with pkgs; [
  nerd-fonts.jetbrains-mono
  ];

  #otras conf
  programs.localsend.enable = true;
  programs.localsend.openFirewall = true;

  programs.hyprland.enable = true;
  security.pam.services.hyprlock = {};
  programs.dconf.enable = true;
  services.flatpak.enable = true;
  services.upower.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  services.syncthing = {
    enable = true;
    user = "andyz07";
    dataDir = "/home/andyz07";
    configDir = "/home/andyz07/.config/syncthing";
    openDefaultPorts = true;
    overrideDevices = false;
    overrideFolders = false;
  };

  programs.steam = {
  enable = true;
  # remotePlay.openFirewall = true;
  # localNetworkGameTransfers.openFirewall = true;
};

hardware.graphics = {
  enable = true;
  enable32Bit = true;
};

  # Swap comprimido en RAM: más rápido que el swap de disco en una laptop de 4 GB.
  zramSwap = {
    enable = true;
    memoryPercent = 50;
    algorithm = "zstd";
    priority = 5;
  };

  system.stateVersion = "26.05";
}
