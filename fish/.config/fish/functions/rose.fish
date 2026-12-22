function rose --description 'Switch Rosé Pine: rose [dawn|moon|toggle]'
    set -l config $HOME/.config
    set -q XDG_CONFIG_HOME; and set config $XDG_CONFIG_HOME

    set -l mode $argv[1]
    if test -z "$mode" -o "$mode" = toggle
        if string match -q '*dawn*' (gsettings get org.gnome.desktop.interface gtk-theme)
            set mode moon
        else
            set mode dawn
        end
    end

    set -l wall
    set -l hx
    set -l gtk
    set -l scheme
    set -l fox
    switch $mode
        case dawn
            set wall Rosé-Pine-Dawn
            set hx rose_pine_dawn
            set gtk rose-pine-dawn-gtk
            set scheme prefer-light
            set fox light
        case moon
            set wall Rosé-Pine-Moon
            set hx rose_pine_moon
            set gtk rose-pine-moon-gtk
            set scheme prefer-dark
            set fox dark
        case '*'
            echo "usage: rose [dawn|moon|toggle]" >&2
            return 1
    end

    # Terminal colours and wallust templates
    wallust theme $wall; or return

    # Helix: edit the theme line, then reload running instances
    set -l hxconf $config/helix/config.toml
    if grep -qE '^theme *=' $hxconf 2>/dev/null
        sed -i --follow-symlinks -E "s/^theme *=.*/theme = \"$hx\"/" $hxconf
        pkill -USR1 -x 'hx|helix'
    else
        echo "rose: add a top-level 'theme = ...' line to $hxconf" >&2
    end

    # GTK 3
    gsettings set org.gnome.desktop.interface gtk-theme $gtk
    gsettings set org.gnome.desktop.interface color-scheme $scheme

    # GTK 4 / libadwaita: link the theme files into the config dir
    for dir in $HOME/.themes $HOME/.local/share/themes /usr/share/themes
        test -d $dir/$gtk/gtk-4.0; or continue
        mkdir -p $config/gtk-4.0
        for item in gtk.css gtk-dark.css assets
            set -l src $dir/$gtk/gtk-4.0/$item
            set -l dest $config/gtk-4.0/$item
            # never overwrite a real file, only our symlinks
            if test -e $dest; and not test -L $dest
                echo "rose: $dest is not a symlink, skipping" >&2
            else if test -e $src
                ln -sfn $src $dest
            else
                rm -f $dest
            end
        end
        break
    end

    echo "Switched to $wall"
end
