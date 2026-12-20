{
  config,
  pkgs,
  lib,
  ...
}:
let
  hyprFiles = [
    ./hyprland.conf
    ./input.hypr
    ./keybinds.hypr
    ./windowrules.hypr
  ];
  hyprlandConfig = lib.concatStringsSep "\n" (map builtins.readFile hyprFiles);
in {

  home.packages = with pkgs; [
    playerctl
    brightnessctl
  ];

  programs.kitty.enable = true;
  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    extraConfig = hyprlandConfig;
    configType = "hyprlang";
  };

}