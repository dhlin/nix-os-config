{
  config,
  pkgs,
  lib,
  ...
}:
# Only applies to the standalone home-manager configuration
lib.mkIf (!config.submoduleSupport.enable) {
  nix = {
    package = pkgs.nix;
    gc = {
      automatic = true;
      options = "--delete-older-than 7d";
    };
    settings = {
      # Nix ignores this setting in a user nix.conf unless the user is trusted.
      # Add this line to /etc/nix/nix.conf instead.
      # auto-optimise-store = true;
      experimental-features = "nix-command flakes";
    };
  };
}
