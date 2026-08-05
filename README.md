[README.md](https://github.com/user-attachments/files/30724411/README.md)
# node7-wardrobe

Saved outfit management for the NODE7 RedM framework.

## Scope

This resource only:

- lists saved outfits;
- saves the currently equipped clothing as an outfit;
- equips saved outfits;
- renames saved outfits;
- deletes saved outfits.

It does not register `/mask`, `/bandana`, `/hat`, `/dress`, `/undress`, individual clothing toggle commands, wearable-state commands, or RSG wardrobe compatibility events.

## Command

- `/wardrobe`

## Dependencies

- `oxmysql`
- `ox_lib`
- `node7-core`
- `node7-appearance`

`node7-barbers` is optional. When running, paid barber state is restored after an outfit is equipped.

## Start order

```cfg
ensure oxmysql
ensure ox_lib
ensure node7-core
ensure node7-appearance
ensure node7-barbers
ensure node7-wardrobe
```
