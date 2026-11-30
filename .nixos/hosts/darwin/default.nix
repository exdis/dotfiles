{ pkgs, inputs, ... }:

{
  imports = [
    inputs.home-manager.darwinModules.home-manager
    ./homebrew.nix
    ./defaults.nix
  ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.extraSpecialArgs = { inherit inputs; };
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

  launchd.user.agents.komorebi = {
    serviceConfig = {
      Label = "dev.exdis.komorebi";
      ProgramArguments = [
        "/opt/homebrew/bin/komorebi"
        "--config"
        "/Users/dkolesnikov/.config/komorebi/komorebi.active.json"
      ];
      RunAtLoad = false;
      KeepAlive = false;
      ProcessType = "Interactive";
      EnvironmentVariables = {
        PATH = "/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin";
      };
      StandardOutPath = "/tmp/komorebi.out.log";
      StandardErrorPath = "/tmp/komorebi.err.log";
    };
  };
  launchd.user.agents.skhd = {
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

  launchd.user.agents.yabai = {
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

  # komorebi 0.1.0 ignores the static animation setting.
  launchd.user.agents.komorebi-animations = {
    serviceConfig = {
      Label = "dev.exdis.komorebi-animations";
      ProgramArguments = [
        "${pkgs.writeShellScript "komorebi-animations-off" ''
          komorebic=/opt/homebrew/bin/komorebic
          i=0
          while [ "$i" -lt 100 ]; do
            "$komorebic" state >/dev/null 2>&1 && break
            sleep 0.3; i=$((i + 1))
          done
          exec "$komorebic" animation disable
        ''}"
      ];
      RunAtLoad = false;
      KeepAlive = false;
      StandardOutPath = "/tmp/komorebi-animations.out.log";
      StandardErrorPath = "/tmp/komorebi-animations.err.log";
    };
  };

  fonts.packages = [ pkgs.nerd-fonts.fira-code ];

  environment.systemPackages = [ pkgs.nixfmt ];
}
