{ lib, pkgs, config, inputs, legacyAppShortcuts ? true, ... }:

# macOS-specific home-manager configuration. Imports the shared cross-platform
# module and adds anything that only applies to the Mac.
let
  # Non-official Homebrew taps that must be trusted (keep in sync with the
  # `taps` in hosts/darwin/homebrew.nix).
  trustedTaps = [
    "azure/functions"
    "koekeishiya/formulae"
    "nikitabobko/tap"
    "oven-sh/bun"
    "powershell/tap"
    "universal-ctags/universal-ctags"
  ];
  homebrewTrustFile = pkgs.writeText "homebrew-trust.json"
    (builtins.toJSON { trustedtaps = trustedTaps; });
in
{
  imports = [ ./common.nix ./weechat.nix ];

  home.username = "dkolesnikov";
  home.homeDirectory = "/Users/dkolesnikov";

  home.stateVersion = "25.05";

  # --- kanata config ----------------------------------------------------
  # ~/.config/kanata.kbd (home-row mods + Cyrillic deflocalkeys). macOS-only
  # here because the config uses deflocalkeys-macos / macos-dev-names-exclude;
  # a Linux host would ship its own .kbd. Static (kanata never writes back), so
  # delivered as a read-only /nix/store copy. The launchd daemon that runs
  # kanata against this path is declared in hosts/darwin/default.nix.
  xdg.configFile."kanata.kbd".source = ./kanata/kanata.kbd;

  # --- AeroSpace (tiling window manager) --------------------------------
  # ~/.config/aerospace/aerospace.toml. Self-contained (no external scripts),
  # static (AeroSpace never writes it back), so delivered as a read-only
  # /nix/store copy. Edit the source then rebuild + reload-config in AeroSpace
  # (alt-shift-semicolon -> esc). The AeroSpace cask is declared via homebrew
  # in Phase 3; obsolete neighbours (yabai, sketchybar, phoenix, skhd) are left
  # unmanaged and retired at the Phase 6 cutover.
  xdg.configFile."aerospace/aerospace.toml".source = ./aerospace/aerospace.toml;

  # --- skhd app launcher + yabai focus engine ---------------------------
  # skhd is a standalone global app launcher (cmd+N -> focus app). Its launchd
  # agent (dev.exdis.skhd, hosts/darwin/default.nix) autostarts it and needs
  # Accessibility on /opt/homebrew/bin/skhd. The cmd+N bindings shell out to
  # the helpers below, which ask dev.exdis.yabai to focus an app's main window
  # across Spaces and displays.
  xdg.configFile."skhd/skhdrc".source = ./skhd/skhdrc;
  xdg.configFile."skhd/yabai-focus.sh".source = ./skhd/yabai-focus.sh;
  xdg.configFile."skhd/yabai-focus-ghostty.sh".source = ./skhd/yabai-focus-ghostty.sh;

  # yabai reads this on start (layout=float, manage=off) so it acts purely as a
  # focus engine and never tiles/moves windows. yabai looks for it at
  # ~/.config/yabai/yabairc; it must be executable (yabai execs it).
  xdg.configFile."yabai/yabairc" = {
    source = ./yabai/yabairc;
    executable = true;
  };

  # Neither skhd nor yabai watch their configs, and their launchd plists don't
  # change when only the (store-symlinked) config changes, so a `darwin-rebuild
  # switch` alone leaves them running the OLD config. skhd reloads on SIGUSR1;
  # yabai reloads by restarting its launchd service (it's nix-managed as
  # dev.exdis.yabai, NOT via `yabai --start-service`, so kickstart the agent
  # rather than `yabai --restart-service`). `|| true` so activation never fails
  # if they aren't running yet.
  home.activation.reloadSkhd = lib.mkIf legacyAppShortcuts (lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    /usr/bin/killall -USR1 skhd 2>/dev/null || true
    /bin/launchctl kickstart -k "gui/$(/usr/bin/id -u)/dev.exdis.yabai" 2>/dev/null || true
  '');

  # --- herdr (experimental tmux alternative) ----------------------------
  # "agent multiplexer" (Rust) from github:ogulcancelik/herdr, built from the
  # flake input. Config ported from the tmux setup (see home/herdr/config.toml).
  # Delivered read-only from the store; herdr would normally write settings back
  # here, so in-app Settings changes won't persist -- edit the source + rebuild.
  home.packages = [
    inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
  xdg.configFile."herdr/config.toml".source = ./herdr/config.toml;
  # Seamless vim/herdr Ctrl+h/j/k/l navigation: the herdr side of
  # paulbkim-dev/vim-herdr-navigation (a plain, non-flake repo input). Bound via
  # [[keys.command]] in herdr/config.toml; the nvim side is in
  # home/nvim/lua/main-config.lua. Needs jq (in homebrew.nix brews).
  xdg.configFile."herdr/navigate.sh".source = "${inputs.vim-herdr-navigation}/navigate.sh";

  # --- Homebrew tap trust -----------------------------------------------
  # Homebrew 6.0 enforces HOMEBREW_REQUIRE_TAP_TRUST by default: it refuses to
  # load formulae/casks from non-official taps unless they're trusted with
  # `brew trust`, which otherwise halts `brew bundle` during activation.
  #
  # Homebrew requires the trust store to be a REAL file in a user-owned,
  # writable directory: a read-only /nix/store symlink (what home.file would
  # create) is rejected with "Refusing to write insecure trust store". So we
  # materialise a real file via an activation script instead. XDG_CONFIG_HOME is
  # unset on this machine, so Homebrew reads ~/.homebrew/trust.json (it would use
  # $XDG_CONFIG_HOME/homebrew/trust.json otherwise).
  #
  # NOTE: nix-darwin runs `brew bundle` BEFORE home-manager activation, so this
  # file is refreshed one generation "behind" -- brew reads the file written by
  # the previous activation, which is fine steady-state. A brand-new machine
  # needs a one-time `brew trust --tap <name>` (or this file written by hand)
  # before the first successful activation.
  home.activation.homebrewTrust = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "${config.home.homeDirectory}/.homebrew"
    run rm -f "${config.home.homeDirectory}/.homebrew/trust.json"
    run ${pkgs.coreutils}/bin/install -m 0644 ${homebrewTrustFile} \
      "${config.home.homeDirectory}/.homebrew/trust.json"
  '';
}
