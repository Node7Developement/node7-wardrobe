# Recipe integration

Start `node7-wardrobe` after `node7-appearance`.

```cfg
ensure oxmysql
ensure ox_lib
ensure node7-core
ensure node7-appearance
ensure node7-barbers
ensure node7-wardrobe
```

No additional SQL is required. Saved outfits use the existing `player_clothing_outfits` table owned by `node7-appearance`.
