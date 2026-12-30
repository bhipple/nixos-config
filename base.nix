# Minimal base environment for all my Nix servers
{ pkgs, ... }:
{
  # Local nixos-unstable checkout, for packages that need to be newer than the
  # system channel. Modules take it as an `unstable` argument.
  _module.args.unstable = import /home/bhipple/git/nixos-unstable {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfree = true;
  };

  console = {
    font = "Lat2-Terminus16";
    keyMap = "us";
  };

  # System profile packages
  environment.systemPackages = with pkgs; [
    chromium
    dmenu
    ffmpeg
    git
    gnupg
    gphoto2
    libimobiledevice  # For iPhone USB tethering
    pass
    pinentry-curses
    python3
    slock
    tmux
    vim
    wget
    xautolock
    xmessage
    zellij
    zsh
  ];

  # Select internationalisation properties.
  i18n = {
    defaultLocale = "en_US.UTF-8";
  };

  nix = {
    settings = {
      auto-optimise-store = true;
      experimental-features = [ "nix-command" "flakes" ];
      trusted-users = [ "bhipple" ];
    };
  };

  nixpkgs.config.allowUnfree = true;

  programs.gnupg.agent = {
    enable = true;
  };

  programs.zsh.enable = true;

  services.cron.enable = true;

  services.openssh = {
    enable = true;
    settings = {
      X11Forwarding = true;
      PasswordAuthentication = false;
    };
  };

  # The NixOS release to be compatible with for stateful data such as databases.
  time.timeZone = "America/New_York";
  users.defaultUserShell = "/run/current-system/sw/bin/zsh";

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.bhipple = {
    isNormalUser = true;
    description = "Benjamin Hipple";
    extraGroups = [ "bhipple" "camera" "networkmanager" "plugdev" "users" "wheel" ];
    openssh.authorizedKeys.keys = [
      # brh-key
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINCyn5P9LSm/yfox7qrbWthnbAI2yQHoXotI/6iNE1XY"
    ];
  };
}
