{ 
  config, 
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
    };
  };

}
