{
  pkgs,
  pkgs-unstable,
  hyprimate,
  hyprscreenshot,
  hyprpaper,
  quickshell,
  ...
}: let
  system = pkgs.stdenv.hostPlatform.system;
  # Upstream's build.sh calls python3 but doesn't list it in nativeBuildInputs.
  hyprimatePkg = hyprimate.packages.${system}.default.overrideAttrs (old: {
    nativeBuildInputs = (old.nativeBuildInputs or []) ++ [pkgs.python3];
  });
  # Hyprland's own polkit agent (falls back to polkit-gnome if the binary moved)
  polkit-agent = pkgs.writeShellScriptBin "polkit-agent" ''
    for p in ${pkgs.hyprpolkitagent}/libexec/hyprpolkitagent ${pkgs.hyprpolkitagent}/bin/hyprpolkitagent; do
      [ -x "$p" ] && exec "$p"
    done
    exec ${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1
  '';
  # video wallpaper: vidwall [toggle|on [file]|off] — random clip from ~/wallpapers/videos
  vidwall = pkgs.writeShellScriptBin "vidwall" ''
    dir="$HOME/wallpapers"
    on() {
      f="''${1:-$(find "$dir" -maxdepth 1 -type f \( -name '*.mp4' -o -name '*.webm' -o -name '*.mkv' \) 2>/dev/null | shuf -n1)}"
      [ -n "$f" ] || { ${pkgs.libnotify}/bin/notify-send -a Wallpaper "No videos" "put some .mp4/.webm in $dir"; exit 1; }
      ${pkgs.mpvpaper}/bin/mpvpaper -f -l bottom -o "no-audio loop hwdec=auto panscan=1.0" '*' "$f"
    }
    off() { pkill "^.?mpvpaper"; }
    case "''${1:-toggle}" in
      on) off; on "$2" ;;
      off) off ;;
      toggle) if pgrep "^.?mpvpaper" >/dev/null; then off; else on; fi ;;
    esac
  '';
in {
  wayland.windowManager.hyprland = {
    enable = true;
    systemd.enable = false;
    package = null;        # system programs.hyprland provides it
    portalPackage = null;  # system provides the matching 1.5.0 portal
  };
  # Stable path for hl.plugin.load; the package is built against the pinned Hyprland.
  home.file.".local/share/hypr/hyprimate.so".source =
    "${hyprimatePkg}/lib/hyprimate.so";

  # Supervised so a crash or OOM collateral kills don't leave the bar missing.
  systemd.user.services.quickshell = {
    Unit = {
      Description = "Quickshell";
      PartOf = ["graphical-session.target"];
      After = ["graphical-session.target"];
      StartLimitIntervalSec = 0;
    };
    Service = {
      ExecStart = "${quickshell.packages.${system}.default}/bin/quickshell -p %h/.config/quickshell";
      Environment = ["QS_DROP_EXPENSIVE_FONTS=1" "XDG_SESSION_TYPE=wayland"];
      Restart = "always";
      RestartSec = 2;
    };
  };

  home.packages = with pkgs; [
    hyprlock
    hypridle
    hyprsunset
    hyprpicker
    hyprpolkitagent
    hyprscreenshot.packages.${system}.default
    hyprpaper.packages.${system}.default
    cliphist
    polkit_gnome
    mpvpaper
    polkit-agent
    vidwall
    pulseaudio # only for the pactl command (device names in the focus panel)
  ];

}
