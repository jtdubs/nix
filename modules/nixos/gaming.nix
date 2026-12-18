{ pkgs, ... }:
{
  # Reusable gaming module (for desktop/gaming hosts like boulder)
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };

  programs.gamescope = {
    enable = true;
    capSysNice = true;
  };

  programs.gamemode = {
    enable = true;
    settings = {
      general = {
        renice = 10;
        inhibit_screensaver = 1;
      };
    };
  };

  environment.systemPackages = with pkgs; [
    mangohud
    prismlauncher
    protontricks
    winetricks
  ];
}
