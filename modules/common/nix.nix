# Nix daemon settings for NixOS and nix-darwin.
{pkgs, ...}: let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;

  # The GC schedule option differs per platform.
  gcSchedule =
    if isDarwin
    then {interval.Day = 7;}
    else {dates = "weekly";};
in {
  nix = {
    gc =
      {
        automatic = true;
        options = "--delete-older-than 7d";
      }
      // gcSchedule;

    optimise.automatic = true;

    # nixos-unified sets this option as a string with mkDefault.
    # NixOS 26.11 accepts only a list of strings, so set a list here.
    settings.experimental-features = ["nix-command" "flakes"];
  };
}
