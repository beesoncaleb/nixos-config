{ 
  config, 
  pkgs, 
  ... 
}: {

  imports = [
    ./quickshell
    ./hyprland
    ./swww
    ../modules/hyprshot.nix
    ../modules/dunst.nix
  ];

  programs = {
    wofi.enable = true;
  };


}
