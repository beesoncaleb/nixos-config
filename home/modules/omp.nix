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

      modelRoles = {
        default = "cursor/composer-2.5:high";
        task = "cursor/composer-2.5:medium";
        plan = "cursor/grok-4.7:medium";
        slow = "cursor/claude-sonnet-5.5:medium";
        smol = "cursor/gemini-3.8-flash:low";
        tiny = "cursor/gemini-3.8-flash:minimal";
        commit = "cursor/gemini-3.8-flash:low";
        vision = "cursor/gemini-3.1-pro:low";
      };

      retry = {
        fallbackChains = {
          default = [ "cursor/grok-4.7:medium" ];
          plan = [ "cursor/claude-sonnet-5.5:medium" ];
        };
      };

      symbolPreset = "nerd";
      compose.shape = "box";
      theme.dark = "titanium"; 
      setupVersion = 3; # leave this here so that oh-my-pi doesn't try to run setup flow
    };
  };

}
