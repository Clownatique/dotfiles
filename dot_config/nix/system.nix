{ config, pkgs, ... }:

let
  # Patched version of the alsa-ucm-conf package to also work on many Chromebooks
  # Including this in all computers shouldn't break audio for non-Chromebooks
  chromebook-ucm-conf =
    with pkgs;
    alsa-ucm-conf.overrideAttrs {
      crosSrc = fetchFromGitHub {
        owner = "WeirdTreeThing";
        repo = "alsa-ucm-conf-cros";
        rev = "a4e92135fd49e669b5ce096439289e05e25ae90c";
        hash = "sha256-3TpzjmWuOn8+eIdj0BUQk2TeAU7BzPBi3FxAmZ3zkN8=";
      };
      postInstall = ''
        cp -R $crosSrc/ucm2/* $out/share/alsa/ucm2
        cp -R $crosSrc/overrides/* $out/share/alsa/ucm2/conf.d
      '';
    };
in
{
  # Chromebook support
  environment.systemPackages = with pkgs; [
  # ectool is used for interacting with the ChromeOS Embedded Controller
  # It is not needed for regular people to use Chromebooks, but it might be a helpful utility for troubleshooting
  # The Framework ectool works well enough for Chromebooks
  # Framework laptops use a similar, if not exact same ChromeOS Embedded Controller
  # The ChromeOS ectool is not packaged in nixpkgs
  # fw-ectool
  # For running the MrChromebox firmware utility script
  # dmidecode
  ];
  # For flashing firmware on Chromebooks
  # For running the MrChromebox firmware utility script
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      libusb1
    ];
  };
  hardware.bluetooth.enable = true ;

  # For SOF audio on Chromebooks, adapted from https://github.com/WeirdTreeThing/chromebook-linux-audio
  environment.sessionVariables.ALSA_CONFIG_UCM2 = "${chromebook-ucm-conf}/share/alsa/ucm2";
  services.pipewire.wireplumber.configPackages = [
    (pkgs.writeTextDir "share/wireplumber/wireplumber.conf.d/51-increase-headroom.conf" ''
      monitor.alsa.rules = [
        {
          matches = [
            {
              node.name = "~alsa_output.*"
            }
          ]
          actions = {
            update-props = {
              api.alsa.headroom = 2048
            }
          }
        }
      ]
    '')
  ];

  ########
  # BOOT #
  ########
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  
  boot = {
    kernelParams = [
      "quiet"
      "rd.udev.log_level=3"
      "rd.systemd.show_status=auto"
      "iomem=relaxed" 
    ];
  };
  imports = [
    "${fetchTarball "https://codeberg.org/wvhulle/bootvine/archive/main.tar.gz"}/nix/nixos-module.nix"
  ];

  services.bootvine.enable = true;
  console = {
    earlySetup = true;
    packages = [ pkgs.fira-code-nerdfont];
    font = "fira-code";
  };


  nixpkgs.config.allowUnfree = true;

  services.avahi = {
  enable = true;
  nssmdns4 = true;
  openFirewall = true;
};

services.printing = {
  enable = true;
  drivers = with pkgs; [
    cups-filters
    cups-browsed
  ];
};
  # FOR SCREEN 
  boot.kernelModules = ["i2c-dev"];
  services.udev.extraRules = ''
        KERNEL=="i2c-[0-9]*", GROUP="i2c", MODE="0660"
  '';

  networking.networkmanager.enable = true;
  services.pipewire.systemWide= true;
  # services.pipewire.enable = false;
  # services.pulseaudio= {
    # enable = true;
    # support32Bit = true;
    # systemWide = true;
  # };

  users.users.nestor = {
    isNormalUser = true;
    description = "nestor";
    extraGroups = [ "networkmanager" "wheel" "i2c" "pipewire" "audio" ];
  };

  # users.users.mopidy.extraGroups = [ "pipewire" "audio" ];
}
