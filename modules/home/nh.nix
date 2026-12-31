# nh: a rebuild front end with build progress and a package diff.
#
# This module puts nh on PATH for every machine type, because NixOS and
# nix-darwin hosts import the home modules too. There is no flake default,
# because each machine keeps its checkout at a different path.
{
  programs.nh.enable = true;
}
