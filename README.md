# AoE4 keymaps

My Age of Empires IV keybinding profiles and game settings, plus a script to move them between this repo and the game.

| File | What it is |
|---|---|
| `MainKey.rkp`, `profile-Tan.rkp` | Keybinding profiles |
| `configuration_system.lua` | Game settings: graphics, audio, mouse, UI |
| `keymap.ps1` | Copies profiles and settings between the repo and the game |

## Install on a PC

Needs Windows and Git. Start the game once so its profile folder exists, then close it.

```powershell
git clone https://github.com/Tantannn/aoe4-keymaps.git
cd aoe4-keymaps
.\keymap.ps1 install
```

Then start the game and select the profile in the keybinding settings.

`install` runs `git pull` first, and backs up any game file it replaces to
`Documents\My Games\Age of Empires IV\keyBindingProfiles-backup\<date-time>\`.
It refuses to run while the game is open.

### Install the game settings too

`install` copies only the keymaps. To replace the game settings as well:

```powershell
.\keymap.ps1 install -Settings
```

The settings include PC-specific values (2560x1440 resolution, graphics quality, window mode).
On a PC with a different monitor or GPU, check them in the game afterwards.

To undo, close the game and copy `configuration_system.lua` from the backup folder to
`Documents\My Games\Age of Empires IV\`.

## Save changes made in the game

Close the game so your changes are written to disk, then:

```powershell
.\keymap.ps1 save
git add *.rkp configuration_system.lua
git commit -m "Update keymap and settings"
git push
```

`save` overwrites the repo's copies of the profiles and settings with the game's.
Run it before `install` if you changed binds or settings in the game.

`local.ini` is left out on purpose: it holds account IDs and match state, and this repo is public.
Map vetoes and the server region are stored there, so they are not saved.

## Troubleshooting

- **"running scripts is disabled on this system"**: run
  `powershell -ExecutionPolicy Bypass -File .\keymap.ps1 install`
- **Profile folder not found**: pass it yourself with
  `.\keymap.ps1 install -GameDir "D:\path\to\keyBindingProfiles"`
