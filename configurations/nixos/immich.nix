{
  config,
  flake,
  ...
}: let
  inherit (flake.inputs) self;
in {
  imports = [
    ./default.nix
    self.nixosModules.immich
  ];

  networking.hostName = "immich";

  # Mount the media disk before starting the server. Already-formatted
  # filesystem; format it yourself first, e.g. `mkfs.ext4 -L immich-media /dev/sdX`.
  # Referenced by label because /dev/sdX names are not stable across reboots.
  systemd.mounts = [
    {
      type = "ext4";
      what = "/dev/disk/by-label/immich-media";
      where = config.services.immich.mediaLocation;
      wantedBy = ["immich-server.service"];
    }
  ];

  nix-os-config = {
    stateVersion = "25.11";
    homeStateVersion = "25.11";
  };
}
