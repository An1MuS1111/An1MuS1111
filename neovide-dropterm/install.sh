#!/bin/sh
# Installs or updates the popup. The Neovim keymap is separate (see README).
set -e
cd "$(dirname "$0")"
config=${XDG_CONFIG_HOME:-$HOME/.config}
mkdir -p "$HOME/.local/bin" "$config/alacritty"
install -m755 bin/neovide-term "$HOME/.local/bin/neovide-term"
sed "s|@HOME@|$HOME|" alacritty/neovide-term.toml.in > "$config/alacritty/neovide-term.toml"

put() { kpackagetool6 -t "$1" -u "$2" 2>/dev/null || kpackagetool6 -t "$1" -i "$2"; }
put KWin/Script kwin-script
put KWin/Effect kwin-effect
kwriteconfig6 --file kwinrc --group Plugins --key neovide-termEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key neovide-term-slideEnabled true

# Keep the popup out of the taskbar from the moment it opens. Doing this only in
# the script is too late: the taskbar has already given it an icon position,
# which makes KWin's own minimize animation run on top of ours.
rule() { kwriteconfig6 --file kwinrulesrc --group "$1" --key "$2" "$3"; }
rule neovide-term Description "Neovide terminal popup"
rule neovide-term wmclass neovide-term
rule neovide-term wmclassmatch 2 # substring: the class ends in a project id
for prop in skiptaskbar skipswitcher skippager; do
    rule neovide-term $prop true
    rule neovide-term ${prop}rule 2
done
rules=$(kreadconfig6 --file kwinrulesrc --group General --key rules)
case ",$rules," in
    *,neovide-term,*) ;;
    *)
        rules=${rules:+$rules,}neovide-term
        rule General rules "$rules"
        rule General count "$(echo "$rules" | tr ',' '\n' | wc -l)"
        ;;
esac

# Reload so updates take effect without logging out.
kwin() { busctl --user call org.kde.KWin "$@" >/dev/null; }
kwin /Scripting org.kde.kwin.Scripting unloadScript s neovide-term
kwin /Effects org.kde.kwin.Effects unloadEffect s neovide-term-slide
kwin /KWin org.kde.KWin reconfigure
kwin /Effects org.kde.kwin.Effects loadEffect s neovide-term-slide
