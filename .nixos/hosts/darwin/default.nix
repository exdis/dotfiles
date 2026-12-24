{ pkgs, inputs, lib, ... }:

let
  # Re-enable after the OmniWM trial, then rebuild to restore the app shortcuts.
  legacyAppShortcuts = false;
in

{
  imports = [
    inputs.home-manager.darwinModules.home-manager
    ./homebrew.nix
    ./defaults.nix
  ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.extraSpecialArgs = { inherit inputs legacyAppShortcuts; };
  home-manager.users.dkolesnikov = import ../../home/darwin.nix;

  home-manager.backupFileExtension = "before-hm";

  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;

  system.stateVersion = 6;

  system.primaryUser = "dkolesnikov";
  users.users.dkolesnikov.home = "/Users/dkolesnikov";

  nix.enable = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  programs.fish.enable = true;

  # Prevent future grabber starts without interrupting live keyboard services.
  system.activationScripts.postActivation.text = ''
    /bin/launchctl disable system/org.pqrs.service.daemon.karabiner_grabber
  '';

  launchd.daemons.kanata = {
    serviceConfig = {
      Label = "dev.exdis.kanata";
      ProgramArguments = [
        "/opt/homebrew/bin/kanata"
        "-c"
        "/Users/dkolesnikov/.config/kanata.kbd"
      ];
      RunAtLoad = true;
      KeepAlive = true;
      StandardOutPath = "/Library/Logs/Kanata/kanata.out.log";
      StandardErrorPath = "/Library/Logs/Kanata/kanata.err.log";
    };
  };

  launchd.user.agents.skhd = lib.mkIf legacyAppShortcuts {
    serviceConfig = {
      Label = "dev.exdis.skhd";
      ProgramArguments = [
        "/opt/homebrew/bin/skhd"
        "-c"
        "/Users/dkolesnikov/.config/skhd/skhdrc"
      ];
      RunAtLoad = true;
      KeepAlive = true;
      ProcessType = "Interactive";
      EnvironmentVariables = {
        PATH = "/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin";
      };
      StandardOutPath = "/tmp/skhd.out.log";
      StandardErrorPath = "/tmp/skhd.err.log";
    };
  };

  launchd.user.agents.yabai = lib.mkIf legacyAppShortcuts {
    serviceConfig = {
      Label = "dev.exdis.yabai";
      ProgramArguments = [ "/opt/homebrew/bin/yabai" ];
      RunAtLoad = true;
      KeepAlive = true;
      ProcessType = "Interactive";
      EnvironmentVariables = {
        PATH = "/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin";
      };
      StandardOutPath = "/tmp/yabai.out.log";
      StandardErrorPath = "/tmp/yabai.err.log";
    };
  };

  fonts.packages = [ pkgs.nerd-fonts.fira-code ];

  environment.systemPackages = [ pkgs.nixfmt ];
}
