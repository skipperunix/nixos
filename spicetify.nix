{ pkgs, ... }:
let
  spotify-shell = pkgs.writeShellScriptBin "spotify-shell" ''
    SRC=${pkgs.spotify}/share/spotify
    VER=${pkgs.spotify.version}
    DEST="$HOME/.local/share/spotify-shell"
    SPICE="$HOME/.config/spicetify"
    PREFS="$HOME/.config/spotify/prefs"

    if [ "$1" = "--colors" ]; then
      [ -f "$DEST/.source" ] && spicetify refresh -n
      exit 0
    fi

    mkdir -p "$SPICE/Themes/Shell" "$HOME/.config/spotify"
    touch "$SPICE/Themes/Shell/user.css" "$SPICE/Themes/Shell/color.ini" "$PREFS"
    sed -i '/^app.last-launched-version=/d' "$PREFS"
    echo "app.last-launched-version=\"$VER\"" >> "$PREFS"

    # primera vez, o Spotify se actualizó: rehacer la copia
    if [ "$(cat "$DEST/.source" 2>/dev/null)" != "$SRC" ]; then
      [ -d "$DEST" ] && chmod -R u+w "$DEST"
      rm -rf "$DEST"; mkdir -p "$DEST"
      cp -a "$SRC/." "$DEST/"; chmod -R u+w "$DEST"
      sed -i "s|$SRC|$DEST|g" "$DEST/spotify"
      rm -rf "$SPICE/config-xpui.ini" "$SPICE/Backup" "$SPICE/Extracted" "$HOME/.local/state/spicetify"
      spicetify >/dev/null 2>&1
      spicetify config spotify_path "$DEST" prefs_path "$PREFS"
      spicetify config current_theme Shell color_scheme shell inject_css 1 replace_colors 1
      spicetify -n backup apply && echo "$SRC" > "$DEST/.source"
    else
      spicetify refresh -n
    fi

    export LD_LIBRARY_PATH="$DEST"
    exec "$DEST/spotify" "$@"
  '';
in
{
  home.packages = [ spotify-shell pkgs.spicetify-cli ];
  xdg.desktopEntries.spotify = {
    name = "Spotify";
    exec = "spotify-shell %U";
    icon = "${pkgs.spotify}/share/spotify/icons/spotify-linux-256.png";
    categories = [ "Audio" "Music" ];
  };
}
