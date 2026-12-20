{
  config,
  pkgs,
  ...
}:
let
  wallpaper = ./cyberpunk_citysky.png;
  setWallpaper = pkgs.writeShellScript "awww-set-wallpaper" ''
    for i in $(seq 1 50); do
      ${pkgs.awww}/bin/awww query >/dev/null 2>&1 && break
      sleep 0.1
    done
    ${pkgs.awww}/bin/awww img ${wallpaper} --resize crop --transition-type none
  '';
in
{
  services.awww.enable = true;

  systemd.user.services.awww.Service.ExecStartPost = "${setWallpaper}";
}
