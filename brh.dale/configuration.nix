{ config, pkgs, unstable, ... }:
{
  imports = [
    ./hardware-configuration.nix

    ../base.nix
    ../brh-base.nix
    ../cron.nix
    ../email.nix
    ../hosts.nix
    ../sudo.nix
    ../udev.nix
    ../xserver.nix

    # VPN
    ../vpn/vpn.nix
  ];

  nixpkgs.config.allowUnfree = true;

  # Camera as webcam support
  programs.gphoto2.enable = true;
  boot.extraModulePackages = [ config.boot.kernelPackages.v4l2loopback ];

  networking.hostName = "brh-dale";

  # The RTL8821CE (rtw88) sleeps between packets with power save on, the likely
  # cause of 100-200ms latency spikes to the router that stalled RDP. This is a
  # desktop on wall power, so keep the radio awake. NetworkManager covers
  # 802.11 power save; the module options cover rtw88's own deep sleep and
  # PCIe ASPM, which cause the same stalls.
  networking.networkmanager.wifi.powersave = false;
  boot.extraModprobeConfig = ''
    options rtw88_core disable_lps_deep=y
    options rtw88_pci disable_aspm=y
  '';

  # Pi-Hole
  networking.nameservers = [ "192.168.1.169" ];
  # FIXME
  #environment.etc = {
  #  "resolv.conf".text = "nameserver 192.168.1.169\n";
  #};

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.efiSysMountPoint = "/boot/efi";

  # Setup keyfile
  boot.initrd.secrets = {
    "/crypto_keyfile.bin" = null;
  };

  services.blueman.enable = true;
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General = {
      Enable = "Source,Sink,Media,Socket";
    };
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia.open = true;
  hardware.nvidia.package = config.boot.kernelPackages.nvidiaPackages.latest;
  hardware.nvidia.modesetting.enable = true;

  services.ollama = {
    enable = true;
    # qwen4 needs ollama >= 0.40.21, newer than the system channel.
    package = unstable.ollama-cuda;
    # Keep in sync with contextWindow in ~/dotfiles/pi/agent/models.json
    environmentVariables = {
      # 48K is the largest that keeps qwen3.6:27b 100% on the 4090
      # (64K spilled ~7-17% to CPU and cut tok/s roughly in half).
      OLLAMA_CONTEXT_LENGTH = "49152";
      # Flash attention + 8-bit KV cache roughly halve context memory.
      OLLAMA_FLASH_ATTENTION = "1";
      OLLAMA_KV_CACHE_TYPE = "q8_0";
    };
    loadModels = [
      "qwen4:35b-a3b"
      "qwen3.6:27b"
      "qwen3.6:35b-a3b"
    ];
  };

  services.influxdb.enable = true;

  system.stateVersion = "25.11";

  # See options with `man mount`
  fileSystems."/".options = [
    "noatime" # Large performance boost
  ];
}
