{ 
  config,
  lib,
  pkgs, 
  omp,
  ... 
}: {

  imports = [
    omp.homeManagerModules.default
  ]; 

  programs.omp = {
    enable = true;

    settings = {
      tui.vimMode = true;
      github.enabled = true;

      modelRoles = {
        default = "cursor/composer-2.5:high";
        task = "cursor/composer-2.5:medium";
        plan = "cursor/grok-4.7:medium";
        slow = "cursor/grok-4.7:high";
        smol = "cursor/composer-2.5:medium";
        tiny = "cursor/composer-2.5:medium";
        commit = "cursor/composer-2.5:low";
      };

      retry = {
        fallbackChains = {
          default = [ "cursor/grok-4.7:medium" ];
        };
      };

      symbolPreset = "nerd";
      compose.shape = "box";
      theme.dark = "titanium"; 
      setupVersion = 3; # leave this here so that oh-my-pi doesn't try to run setup flow
    };
  };

  # Sticky user rule: ~/.omp/agent/RULES.md applies to every omp session.
  home.file.".omp/agent/RULES.md" = lib.mkIf config.programs.omp.enable {
    text = ''
      # Nix-only system dependencies

      When you need a dependency that cannot be added on a project basis in `package.json` (or an equivalent project-local package manifest), you must **never** install it at user or system scope outside Nix/NixOS.

      Do **not** use distribution package managers (`apt`, `dnf`, `pacman`, etc.), `brew`, `pip install --user`, `cargo install` into `~/.cargo`, curl-to-bash installers, or other ad-hoc global installs.

      Remedy missing dependencies in this order:

      1. **One-off use (preferred):** run commands inside a temporary environment, for example:
         ```bash
         nix-shell -p <packages> --run '<command>'
         ```
         or enter `nix-shell -p <packages>` and run from that shell.

      2. **Repeated project use (preferred over global config):** add or update a project-level `flake.nix` with a `devShell`, then maintain and enter a cached profile:
         ```bash
         nix develop --profile ./profile .
         nix develop ./profile
         ```

      3. **Last resort:** if a project-level flake is not viable, ask the user whether to add the dependency to NixOS or Home Manager under `~/.nixos/`. Do not edit that tree without explicit approval.
    '';
  };

}
