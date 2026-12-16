{ pkgs, ... }:
{
  # Reusable gaming module (for desktop/gaming hosts like beefcake)
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };

  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    prismlauncher
    protontricks
    winetricks
  ];
}
