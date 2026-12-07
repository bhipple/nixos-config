# Base defaults for my personal machines
{ pkgs, ... }:
{

  imports = [
    ./vpn/speedify.nix
  ];

  hardware.graphics.enable = true;

  location = {
    latitude = 40.71427;
    longitude = -74.00597;
  };

  networking.firewall =
    let
      ssh = [ 22 ];
      war-of-the-ring = [ 4747 ];
    in
    {
      enable = true;
      allowedTCPPorts = ssh ++ war-of-the-ring;
      allowedUDPPorts = [];
    };

  networking.networkmanager.enable = true;

  programs.browserpass.enable = true;
  programs.dconf.enable = true;
  programs.steam.enable = true;

  security.rtkit.enable = true;  # for pipewire, per recommendation

  services = {
    avahi = {
      enable = true;
      nssmdns4 = true;
      settings.publish = {
        disable-publishing = false;
        disable-user-service-publishing = false;
        publish-addresses = true;
        publish-domain = true;
        publish-hinfo = true;
        publish-workstation = true;
      };
    };
    blueman.enable = true;
    fwupd.enable = true;
    gnome.gnome-keyring.enable = true;

    hardware.bolt.enable = true;

    nginx = {
      enable = true;
      config = ''
        events { }
        http {
          server {
            listen 80;
            root /home/bhipple/public_html;
            location / {
              index index.html;
              autoindex on;

              sendfile on;
              tcp_nopush on;
              tcp_nodelay on;
              keepalive_timeout 65;
            }
          }
        }
      '';
    };

    # https://nixos.wiki/wiki/PipeWire
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      # If you want to use JACK applications, uncomment this
      #jack.enable = true;
    };

    syncthing = {
      enable = true;
      user = "bhipple";
      group = "users";
      dataDir = "/home/bhipple/syncthing";
      openDefaultPorts = true;
    };
    tailscale = {
      enable = true;
      useRoutingFeatures = "both";
      extraUpFlags = ["--advertise-exit-node"];
    };
  };

  users.extraGroups = {
    plugdev = { gid = 500; };
  };
}
