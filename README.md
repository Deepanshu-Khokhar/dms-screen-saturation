# Screen Saturation for DMS

Adds a saturation slider to the [Dux Modular Shell](https://github.com/duxlabs-dev/dux-shell) Control Center on [Niri](https://github.com/niri-wm/niri). Choose 0% for grayscale, 100% for normal, or up to 200% for more vivid colors. A patched Niri can also sharpen text and other edges. Both controls move in 5-point steps.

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

The slider applies the level when you release it. **Reset to 100%** turns off that filter without changing the other one. You can also use:

```sh
dms ipc call screenSaturation status
dms ipc call screenSaturation set 120
```

The plugin uses one click-through overlay per monitor and applies both filters in the same rendering pass. These are compositor effects, not monitor settings. All monitors share the same levels. Higher saturation can clip colors. When both filters are at 100%, there is no overlay.

If the slider changes but colors do not, check that the Niri include is present and the config validates. Installing or updating the plugin does not edit Niri's config or refresh the copied rules.

After updating an already loaded copy of the plugin, reload DMS so it picks up the new JavaScript. On a systemd session, use `systemctl --user reload dms.service`. This does not restart Niri.

## Optional sharpness

Stock Niri cannot apply sharpness. Saturation still works on stock Niri with the original or the current saturation rules.

1. Apply [`niri/niri-26.04-sharpness.patch`](niri/niri-26.04-sharpness.patch) to the upstream Niri `v26.04` tag (`8ed0da44d974c32c6877d2f4630c314da0717ecb`) in a separate checkout. Use Niri's build prerequisites, then build with `cargo build --locked --release --bin niri`. Start the patched binary in a test session before replacing any custom Niri build.
2. In that session's Niri config, use the **current** `screen-saturation.kdl` and add `screen-sharpness.kdl` from the plugin's `niri/` directory. Include both files, with the sharpness include after saturation:

   ```kdl
   include "cfg/screen-saturation.kdl"
   include "cfg/screen-sharpness.kdl"
   ```

   Validate with the patched binary and reload that session's config before enabling the control. Do not include `screen-sharpness.kdl` in a stock Niri session.
3. In **DMS Settings → Plugins → Screen Saturation**, enable **Sharpness**. The existing tile becomes **Display filters**. Sharpness ranges from **100% (off)** to **150%**; try **125%** first.

```sh
dms ipc call screenSaturation sharpnessStatus
dms ipc call screenSaturation setSharpness 125
```

To return to stock Niri, disable **Sharpness** in the plugin settings and remove the sharpness include before switching binaries. Keep the saturation include.

For [niri-tablet `v26.04.20`](https://github.com/GGEZUS/niri-tablet/tree/v26.04.20), apply that release's `pkg/*.patch` series to upstream `v26.04` first, then apply the sharpness patch on top. This preserves the tablet patch set and lets you keep your existing gesture configuration.

### Regenerate the rules

After changing slider levels, update the constants in `niri/generate-rules.py` to match `Saturation.js` and run `python3 niri/generate-rules.py`. Verify with `python3 niri/generate-rules.py --check` and `node --test tests/rules.test.mjs`.

## Uninstall

Remove the tile, disable the plugin in **Settings → Plugins**, and remove its plugin directory. In Niri, remove the plugin's include lines and copied rules files, then validate and reload.
