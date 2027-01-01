# Free RAM

Crystal's unused systems left some RAM that new features can use.
Remove or shrink an entry here (and its label in [ram/wram.asm](/ram/wram.asm)) when something takes it.

## Not saved

| Where                       | Bytes | Notes |
|-----------------------------|------:|-------|
| WRAM bank 7, `$d000`-`$d3ff`  | 1,024 | Was the end of the window stack. Only visible with `rWBK` = 7. The linker puts new sections here by itself. |
| WRAM bank 5, `$d191`-`$d1ff`  |   111 | Between `wLYOverrides` and `wLYOverridesBackup`. The linker puts new sections here by itself. |
| `wFreeBytes` (WRAM bank 0)  |    36 | After the sprite animations. Always visible. |

The window stack has `$c00` bytes left. The deepest that the menus go is 1,966 bytes (START menu and two whole screens).
`_PushWindow` doesn't back up tiles once less than `$300` bytes are left, so a deeper menu can't write below the stack.

## Saved

These keep the places of what was there, so that older saves still load. Don't move them.

| Where         | Bytes | What was there | In older saves |
|---------------|------:|----------------|----------------|
| `wFreeSaved0` |    40 | scene ids of the original maps | 0 |
| `wFreeSaved1` |    14 | mobile adapter | 0 |
| `wFreeSaved2` |    23 | mobile adapter | 0 |
| `wFreeSaved3` |    33 | phone numbers  | 0 |
| `wFreeSaved4` |    49 | caught Pokémon of the Bug-Catching Contest | 0 |
| `wFreeSaved5` |    13 | Magikarp record | 3, 6, "RALPH@", 0... |

`wFreeSaved3`, `wFreeSaved4` and `wFreeSaved5` share their bytes with labels of code that nothing in the generated world runs.
Remove that code before using them if it could ever run.
