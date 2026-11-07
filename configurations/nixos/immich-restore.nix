{flake, ...}: let
  inherit (flake.inputs) self;
in {
  imports = [
    ./default.nix
    self.nixosModules.immich-restore
  ];

  networking.hostName = "immich-restore";

  # exFAT backup disk. exFAT has no unix ownership, so hand everything to the
  # immich user and keep it readable for postgres to load the dump.
  systemd.mounts = [
    {
      type = "exfat";
      what = "/dev/disk/by-label/PhotoBackup";
      where = "/var/lib/immich-restore";
      options = "uid=immich,gid=immich,umask=0022";
      wantedBy = ["immich-server.service" "immich-restore.service"];
    }
  ];

  nix-os-config = {
    stateVersion = "25.11";
    homeStateVersion = "25.11";
  };
}
