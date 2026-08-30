# spotify-url-helper

Opens `open.spotify.com` links in the Spotify desktop app instead of a browser.

Installs a `.desktop` entry that declares itself as an `http`/`https` handler, so it shows up in
application choosers such as [Junction](https://apps.gnome.org/Junction/) alongside your browsers.
Pick **Spotify Helper** and the link is converted to a `spotify:` URI and handed to Spotify.

Supports:

- `https://open.spotify.com/<type>/<id>` (track, album, playlist, artist, episode, show, ...)
- Localised paths such as `open.spotify.com/intl-fr/track/...`
- `spotify.link` / `spotify.app.link` short links (resolved with `curl`)
- Spotify installed natively (`spotify` on `PATH`) or as Flatpak (`com.spotify.Client`)

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/ReyArlena/spotify-url-helper/main/install.sh | sh
```

Or from a clone:

```sh
git clone https://github.com/ReyArlena/spotify-url-helper
cd spotify-url-helper
sh install.sh
```

Files are installed per-user, no root required:

| File | Purpose |
| ---- | ------- |
| `~/.local/bin/spotify-url-helper` | URL to URI conversion and launch |
| `~/.local/share/applications/spotify-url-helper.desktop` | Makes the helper visible to link choosers |

Requirements: `curl`, Spotify desktop app. `desktop-file-utils` is optional (used to refresh the
desktop database if present).

## Uninstall

```sh
sh install.sh --uninstall
```

Or download and run it directly:

```sh
curl -fsSL https://raw.githubusercontent.com/ReyArlena/spotify-url-helper/main/install.sh | sh -s -- --uninstall
```

## Usage with Junction

1. Install [Junction](https://apps.gnome.org/Junction/) (`sudo pacman -S junction` on Arch, or
   Flatpak `re.sonny.Junction`)
2. Set **Junction** (not this helper) as the default `http`/`https` handler:

   ```sh
   xdg-mime default re.sonny.Junction.desktop x-scheme-handler/http x-scheme-handler/https
   ```

3. Open any link. Junction shows a picker listing your browsers and **Spotify Helper**.
   Choose the helper for Spotify links and a browser for everything else.

Any other chooser that reads `x-scheme-handler/http` desktop entries works the same way.

Do not set Spotify Helper itself as the default handler. It only understands Spotify links, so
every other URL would fail with `Could not parse Spotify URL`.

## Manual use

```sh
spotify-url-helper https://open.spotify.com/track/4uLU6hMCjMI75M1A2tKUQC
spotify-url-helper --print https://open.spotify.com/album/1ATL5GLyefJaxhQzSPVrLX   # prints spotify:album:...
```
