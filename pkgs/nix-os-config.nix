# The 'nix run' activation script.
#
# Kept out of packages/ so autowiring does not callPackage it with no arguments.
#
# The script activates the flake in $PWD, so a downstream repo activates its
# own configurations.
#
# nh does the rebuild. It shows build progress and a package diff, and it asks
# for sudo itself when the activation needs root.
#
# --remote copies the flake to a host and runs the script there. The remote
# host evaluates the configuration, so $USER and the platform are the remote
# values.
{
  lib,
  stdenv,
  writeShellScriptBin,
  nh,
  jq,
  openssh,
}:
writeShellScriptBin "nix-os-config" (''
    # Usage:
    #   nix run                                    # the "default" configuration
    #   nix run . -- laptop                        # the configuration named "laptop"
    #   nix run . -- laptop --show-trace           # flags after the name go to nh
    #   nix run . -- laptop --remote user@host     # activate "laptop" on user@host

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

    # --remote <ssh target>: activate on that host, then stop.
    if [ "''${1:-}" = "--remote" ]; then
      if [ -z "''${2:-}" ]; then
        echo "error: --remote needs an SSH target, for example user@host" >&2
        exit 1
      fi
      target="$2"
      shift 2

      # Copy the flake and its locked inputs to the remote store.
      echo ">>> copying the flake to $target" >&2
      if ! archive=$(nix flake archive --json --to "ssh-ng://$target" .); then
        echo "error: could not copy the flake to $target" >&2
        exit 1
      fi
      src=$(printf '%s' "$archive" | ${jq}/bin/jq -r .path)

      # Run the copied flake on the remote host.
      #
      # Do not cd into the snapshot. From a working directory in /nix/store,
      # nix builds a flake attribute as the flake source itself, and nh reads
      # "." as a store path, not as a flake.
      ref=$(printf '%q' "path:$src")
      remote_cmd="NIX_OS_CONFIG_FLAKE=$ref nix --extra-experimental-features 'nix-command flakes' run $ref --"
      for arg in "$name" "$@"; do
        remote_cmd="$remote_cmd $(printf '%q' "$arg")"
      done
      echo ">>> activating $name on $target" >&2
      exec ${openssh}/bin/ssh -t "$target" "$remote_cmd"
    fi

    # --remote sets NIX_OS_CONFIG_FLAKE; otherwise use the flake in $PWD.
    flake="''${NIX_OS_CONFIG_FLAKE:-.}"

    # Evaluating the configurations reads $USER / $SUDO_USER, so --impure is
    # always on; any further arguments go to nh as given.
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    exec ${nh}/bin/nh darwin switch "$flake" --hostname "$name" --impure "$@"
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    if [ -e /etc/NIXOS ]; then
      exec ${nh}/bin/nh os switch "$flake" --hostname "$name" --impure "$@"
    else
      exec ${nh}/bin/nh home switch "$flake" --configuration "$name" --impure "$@"
    fi
  '')
