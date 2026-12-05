###############################################################################
# Configuration.nix
###############################################################################

{ config, pkgs, lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./user.nix
    ./networking.nix
    ./environment.nix
    ./services.nix
    ./programs.nix
    ./virtualization.nix
  ];

  # UEFI boot. If early Insyde firmware fights systemd-boot,
  # switch to GRUB instead of debugging EFI vars.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.editor = true;
  boot.loader.efi.canTouchEfiVariables = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
  };

  # Default release kernel avoids needless churn for v4l2loopback on older hardware.
  boot.kernelPackages = pkgs.linuxPackages;

  boot.extraModulePackages = with config.boot.kernelPackages; [
    v4l2loopback
  ];

  boot.initrd.systemd.enable = true;
  boot.initrd.kernelModules = [ "i915" ];
  boot.blacklistedKernelModules = [ "nvidia" ];

  hardware.enableRedistributableFirmware = true;

  # Keep nomodeset isolated to a fallback boot entry.
  specialisation.safe-graphics.configuration = {
    boot.kernelParams = [ "nomodeset" ];
  };

  swapDevices = [{
    device = "/var/lib/swapfile";
    size = 8 * 1024;
  }];

  services.fstrim = {
    enable = true;
    interval = "weekly";
  };

  networking.hostName = "Pink";
  networking.networkmanager.enable = true;

  time.timeZone = "America/Detroit";
  services.ntp.enable = true;

  i18n.defaultLocale = "en_US.UTF-8";
  console = {
    font = "Lat2-Terminus16";
    useXkbConfig = true;
  };

  security.polkit.enable = true;

  services.xserver.enable = true;
  services.xserver.xkb.layout = "us";
  # services.xserver.xkbOptions = "eurosign:e,caps:escape";

  services.journald.extraConfig = "SyncIntervalSec=0";

  # Mesa picks `crocus` automatically for HD Graphics 3000 (OpenGL 3.3, no Vulkan).
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-vaapi-driver # i965 VA-API (H.264/MPEG-2/VC-1; no VP9/AV1 on Sandy Bridge)
    ];
  };

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    extraConfig = {
      pipewire-pulse = {
        "pulse.min.quantum" = "1024/48000";
      };
    };
  };

  users.users.root.hashedPassword = "!";

  environment.systemPackages = with pkgs; [
    wget
    pavucontrol
    networkmanagerapplet
    btop
    gitFull
    usbutils
    coreutils-full
    labwc
    udiskie
    zip
    unzip
    bat
    eza
    playerctl
    nix-index
    lxqt.lxqt-policykit
    polkit_gnome
  ];

  nixpkgs.config.allowUnfree = true;

  fonts = {
    fontconfig.enable = true;
    fontDir.enable = true;
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      liberation_ttf
      fira
      nerd-fonts.zed-mono
      nerd-fonts.ubuntu-sans
      nerd-fonts.ubuntu-mono
      nerd-fonts.hack
      nerd-fonts.victor-mono
      nerd-fonts.jetbrains-mono
      dejavu_fonts
    ];
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };
  services.blueman.enable = true;

  environment = {
    shellAliases = {
      vi = "nvim";
      vim = "nvim";
    };
    variables = {
      EDITOR = "nvim";
      SUDO_EDITOR = "nvim";
      VISUAL = "nvim";
    };
    sessionVariables = {
      LIBVA_DRIVER_NAME = "i965";
    };
  };

  system.stateVersion = "26.05";
}
