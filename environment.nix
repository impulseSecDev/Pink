###############################################################################
#  Environment
###############################################################################
{ config, pkgs, inputs, ... }:

{
  security.polkit.enable = true;

  # Enable Desktop Environment
  services = {
    displayManager.sddm = {
      enable = true;
      wayland.enable = true;
    };
    xserver = {
      desktopManager = {
        #lxqt.enable = true;
        plasma6.enable = true;
      };
    };
  };  

  programs = {
    niri.enable = true;
    xwayland.enable=true;
  };

  programs.hyprland = {
    enable = true;
    withUWSM = true; # recommended for most users
    xwayland.enable = true; # Xwayland can be disabled.
  };

  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
    config = {
      # Specifically tell Niri to use the GTK portal for most things
      # but GNOME is often needed for the actual screencast backend.
      niri = {
        default = [ "gnome" "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ]; # Prevents crashes if Nautilus isn't installed
      };
    };

    extraPortals = with pkgs; [
      xdg-desktop-portal-gnome
      xdg-desktop-portal-gtk
      kdePackages.xdg-desktop-portal-kde
      xdg-desktop-portal-hyprland
    ];
  };

  security.rtkit.enable = true;
}

