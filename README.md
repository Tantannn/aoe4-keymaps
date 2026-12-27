# AoE4 keymaps

My Age of Empires IV keybinding profiles, plus a script to move them between this repo and the game.

| File | What it is |
|---|---|
| `MainKey.rkp`, `profile-Tan.rkp` | Keybinding profiles |
| `keymap.ps1` | Copies profiles between the repo and the game |

## Install on a PC

Needs Windows and Git. Start the game once so its profile folder exists, then close it.

```powershell
git clone https://github.com/Tantannn/aoe4-keymaps.git
cd aoe4-keymaps
.\keymap.ps1 install
```

Then start the game and select the profile in the keybinding settings.

`install` runs `git pull` first, and backs up any game profile it replaces to
`Documents\My Games\Age of Empires IV\keyBindingProfiles-backup\<date-time>\`.
It refuses to run while the game is open.

## Save changes made in the game

Close the game so your changes are written to disk, then:

```powershell
.\keymap.ps1 save
git add *.rkp
git commit -m "Update keymap"
git push
```

`save` overwrites the repo's copies with the game's. Run it before `install` if you changed binds in the game.

## Troubleshooting

- **"running scripts is disabled on this system"**: run
  `powershell -ExecutionPolicy Bypass -File .\keymap.ps1 install`
- **Profile folder not found**: pass it yourself with
  `.\keymap.ps1 install -GameDir "D:\path\to\keyBindingProfiles"`
