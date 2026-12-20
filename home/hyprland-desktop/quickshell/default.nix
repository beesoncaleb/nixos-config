{
  pkgs,
  unstable-pkgs,
  ...
}: {
  programs.quickshell = {
    enable = true;
    package = unstable-pkgs.quickshell;
  };

  home.packages = with pkgs; [
    papirus-icon-theme
    adwaita-icon-theme
  ];

  gtk.iconTheme = {
    name = "Papirus-Dark";
    package = pkgs.papirus-icon-theme;
  };

  xdg.configFile = {
    "quickshell/shell.qml".source = ./shell.qml;
    "quickshell/Bar.qml".source = ./Bar.qml;
    "quickshell/Sys.qml".source = ./Sys.qml;
  };
}
