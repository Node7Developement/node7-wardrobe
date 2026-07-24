[README.md](https://github.com/user-attachments/files/30333593/README.md)
# node7-wardrobe

Ox_lib wardrobe toggles and outfit menu for the NODE7 RedM stack.

## Requirements

- ox_lib
- node7-appearance

This resource does not use NUI, node7-menu-base, node7-clothing, charselect, or respawn logic.

## Commands

- `/wardrobe`
- `/dress`
- `/undress`
- `/hat`, `/shirt`, `/pants`, `/boots`, `/coat`, `/vest`, and other RSG-style clothing toggles

## Start order

```cfg
ensure ox_lib
ensure oxmysql
ensure node7-core
ensure node7-appearance
ensure node7-wardrobe
```

Start `node7-wardrobe` after `node7-appearance` so it owns the wardrobe commands.
