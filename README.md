# Quick Skin Changer (Openplanet plugin)

A menu for swapping your vehicle skin in Trackmania (2020) without digging
through the garage. Client-side only; affects only what you see.

## Features

- A dropdown in Openplanet's **Plugins** menu ("Quick Skin Changer") listing:
  - **Favorites** — the vehicle skins you've favorited in your in-game garage
    (via Nadeo's account-skin API)
  - **Prestiges** — your earned prestige skins
- "Reset to default" to go back to no skin / no prestige.

## How applying works

Trackmania resolves your equipped (account) skin only when it loads into a
map/playground. After picking a skin, the change becomes visible the next time
you enter a map — backing out to the menu and re-entering is enough. On
servers, it shows up at the next map change.

Respawning or opening the pause menu does *not* re-resolve the skin.

That's a game limitation, not a plugin one: there's no supported way to hot-swap
a skin on a live vehicle entity.

## Build & install

- `make install` — copies the plugin source folder into your Openplanet plugins
  directory (set `PLUGIN_DIR=` on the command line or edit the `Makefile` to
  change the destination). Folder-installed plugins load as source, which is
  ideal while iterating.
- `make build` — packages `info.toml` + `src/` into `QuickSkinChanger.op` for
  sharing (the `.op` is just a zip; don't install it alongside the folder, or
  Openplanet sees the plugin twice).
- `make clean` — remove the packaged `.op`.

KDevelop is wired up too: the project's Custom Build System runs `make build`
as the Build action and `make install` as the Install action, so you can use
Project → Build and Project → Install (or the Buildset) from inside the IDE.

The destination used here is the standard Steam/Proton path:
`~/.local/share/Steam/steamapps/compatdata/2225070/pfx/drive_c/users/steamuser/OpenplanetNext/Plugins/`.

## Publishing

The plugin is packaged as `QuickSkinChanger.op` (`make build`). To publish on
openplanet.dev:

1. Create the plugin page at <https://openplanet.dev/plugins/admin/new>.
2. Upload the `.op`, then add a description and screenshots on the plugin page.
3. Submit for review — file signing is handled automatically by the review
   system. Once approved, later versions are uploaded the same way.

## Requirements

- Trackmania (2020) with Openplanet
- Custom (club) skins require Club access (`Permissions::UseCustomSkin()`);
  prestige skins work without it
- On servers that force skins off, skins won't show unless you also use
  [Force Skins On](https://openplanet.dev/plugin/force-skins-on)

## Credits / prior art

- [chipsTM/tm-random-skin](https://github.com/chipsTM/tm-random-skin) — the
  account-skin equip API usage (`CGameDataFileManagerScript::AccountSkin_NadeoServices_*`,
  `CGameUserManagerScript::Prestige_*`) is based on that plugin's approach.
