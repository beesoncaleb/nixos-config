{ 
  config, 
  pkgs, 
  username,
  agenix,
  omp,
  ... 
}: {
  imports = [
        # Fix this later, you just moved the simple installation lines to files and it's dumb
        ../../home/hyprland-desktop
        ../../home/neovim

        ../../home/modules/bash.nix
        ../../home/modules/java.nix
        ../../home/modules/thokr.nix
        ../../home/modules/delta.nix
        ../../home/modules/gdrive.nix
        ../../home/modules/cursor.nix
        ../../home/modules/sioyek.nix

        # omp bullshit
        omp.homeManagerModules.default
  ];

  home = {
    inherit username;
    homeDirectory = "/home/${username}";

    packages = with pkgs; [
      discord
      gh
      gcc
      gnumake
      gdb
      wl-clipboard
      upower
      file
      feh
      dbeaver-bin
      xournalpp
      keymapp
      opencode
      bat
      spotify
      cloc
      nmap
      opentofu
      awscli2
      ticktick
      obsidian
      foliate

      # Install agenix cli
      agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };

  programs = {
    firefox = {
      enable = true;
      configPath = "${config.xdg.configHome}/mozilla/firefox";
    };

    google-chrome.enable = true;

    obs-studio.enable = true;

    git = {
      enable = true;

      settings = {
        user.name = "beesoncaleb";
        user.email = "caleb.f.beeson@gmail.com";
        init.defaultBranch = "main";
        url."git@github.com:".insteadOf = "https://github.com/";
      };
    };

    omp = {
      enable = true;
    };

  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "25.05"; # Please read the comment before changing.
}
