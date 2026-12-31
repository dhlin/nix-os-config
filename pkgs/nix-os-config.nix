# The 'nix run' activation script.
#
# Kept out of packages/ so autowiring does not callPackage it with no arguments.
#
# The script always activates the flake in $PWD, so a downstream repo activates
# its own configurations.
#
# nh does the rebuild. It shows build progress and a package diff, and it asks
# for sudo itself when the activation needs root.
{
  lib,
  stdenv,
  writeShellScriptBin,
  nh,
}:
writeShellScriptBin "nix-os-config" (''
    # Usage:
    #   nix run                            # the "default" configuration
    #   nix run . -- laptop                # the configuration named "laptop"
    #   nix run . -- laptop --show-trace   # flags after the name go to nh

    # An optional leading configuration name, then flags for nh.
    name=default
    case "''${1:-}" in
      "" | -*) ;;
      *)
        name="$1"
        shift
        ;;
    esac

    # nh runs `nix` itself. Enable flakes for that run, because a first run
    # can happen before nix.conf enables them.
    export NIX_CONFIG="extra-experimental-features = nix-command flakes
    ''${NIX_CONFIG:-}"

    # Evaluating the configurations reads $USER / $SUDO_USER, so --impure is
    # always on; any further arguments go to nh as given.
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    exec ${nh}/bin/nh darwin switch . --hostname "$name" --impure "$@"
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    if [ -e /etc/NIXOS ]; then
      exec ${nh}/bin/nh os switch . --hostname "$name" --impure "$@"
    else
      exec ${nh}/bin/nh home switch . --configuration "$name" --impure "$@"
    fi
  '')
