{
  config,
  flake,
  pkgs,
  ...
}: let
  postgresPackage = pkgs.postgresql_18;

  immichPackage = flake.inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.immich;
in {
  services.postgresql.package = postgresPackage;

  # Ensure the Immich server waits for the media disk to be mounted and fails if it is not available.
  # The disk itself is mounted by the host config.
  systemd.services.immich-server.unitConfig.RequiresMountsFor = [config.services.immich.mediaLocation];

  services.immich = {
    enable = true;
    host = "0.0.0.0";
    port = 2283;

    mediaLocation = "/var/lib/immich";

    machine-learning.enable = true;

    database = {
      enable = true;
      createDB = true;
      name = "immich";
      user = "immich";
    };
    redis.enable = true;
    package = immichPackage;
  };
}
