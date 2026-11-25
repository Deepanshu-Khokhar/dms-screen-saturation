# Screen Saturation for DMS

Adds a saturation slider to the [Dux Modular Shell](https://github.com/duxlabs-dev/dux-shell) Control Center on [Niri](https://github.com/niri-wm/niri). Choose 0% for grayscale, 100% for normal, or up to 200% for more vivid colors. The slider moves in 5-point steps.

**Requirements:** DMS 2.1.0 or newer and Niri 26.04 with `background-effect` support. Tested with DMS 2.1.2 and Niri 26.04 on Fedora.

## Install

Clone the plugin into your DMS plugin directory:

```sh
plugins="${XDG_CONFIG_HOME:-$HOME/.config}/dms/plugins"
mkdir -p "$plugins" &&
    git clone https://github.com/Deepanshu-Khokhar/dms-screen-saturation.git "$plugins/screenSaturation"
```

**Niri setup is required.** Copy the bundled rules into `cfg/` next to your active Niri `config.kdl`. The commands below use Niri's default config location; adjust `niri_config` if yours is elsewhere. They refuse to overwrite an existing rules file.

```sh
plugins="${XDG_CONFIG_HOME:-$HOME/.config}/dms/plugins"
niri_config="${XDG_CONFIG_HOME:-$HOME/.config}/niri"
mkdir -p "$niri_config/cfg" &&
    cp --update=none-fail "$plugins/screenSaturation/niri/screen-saturation.kdl" \
        "$niri_config/cfg/screen-saturation.kdl"
```

Add this line once at the top level of `config.kdl`:

```kdl
include "cfg/screen-saturation.kdl"
```

Validate and reload without restarting Niri:

```sh
niri validate && niri msg action load-config-file
```

If you use a non-default config path, pass it to `niri validate -c /path/to/config.kdl`.

1. Open **DMS Settings → Plugins** and enable **Screen Saturation**. Scan for plugins if it is not listed.
2. Open the **Control Center**, enter edit mode, and choose **Add widget → Screen Saturation**. Select **Finish**.

## Use

The slider applies the level when you release it. **Reset to 100%** removes the filter. You can also use:

```sh
dms ipc call screenSaturation status
dms ipc call screenSaturation set 120
```

The plugin uses one click-through overlay per monitor. Niri applies saturation to the desktop behind it; it is not a hardware color adjustment. All monitors share the same level. Non-neutral settings add a full-screen rendering pass per output and higher values can clip colors. At 100% there is no overlay.

If the slider changes but colors do not, check that the Niri include is present and the config validates. Installing or updating the plugin does not edit Niri's config or refresh the copied rules.

## Uninstall

Remove the tile, disable the plugin in **Settings → Plugins**, and remove its plugin directory. In Niri, remove only the `include "cfg/screen-saturation.kdl"` line and the copied rules file, then validate and reload.
