# Hichchi Headphones v1.3.0

A lightweight multi-framework FiveM headphones item with automatic inventory compatibility. Players can use the item to play YouTube videos, playlists, YouTube mixes, direct audio streams, and radio URLs through a clean `ox_lib` menu.

## Framework Support

- Qbox
- QBCore
- ESX when using ox_inventory

## Inventory Support

- ox_inventory
- qb-inventory on QBCore/Qbox

`Config.Inventory = 'auto'` automatically prefers ox_inventory when it is running and falls back to qb-inventory.

## Requirements

Always required:

- `ox_lib`
- `xsound`

One supported inventory:

- `ox_inventory`, or
- `qb-inventory`

When using qb-inventory, use QBCore or Qbox.

## Installation - ox_inventory

1. Copy `hichchi_headphones` into your resources directory.
2. Copy `hichchi_headphone.png` to `ox_inventory/web/images/hichchi_headphone.png`.
3. Add the contents of `ox_inventory_item.lua` to `ox_inventory/data/items.lua`.
4. Keep `Config.Inventory = 'auto'` or set it to `'ox'`.
5. Ensure resources in this order:

```cfg
ensure ox_lib
ensure ox_inventory
ensure xsound
ensure hichchi_headphones
```

The original v1.2.0 ox_inventory item-use flow is preserved.

## Installation - qb-inventory

1. Copy `hichchi_headphones` into your resources directory.
2. Copy `hichchi_headphone.png` to `qb-inventory/html/images/hichchi_headphone.png`.
3. Add the contents of `qb_inventory_item.lua` to `qb-core/shared/items.lua` or the equivalent shared item location used by your QBCore/Qbox setup.
4. Keep `Config.Inventory = 'auto'` or set it to `'qb'`.
5. Keep `Config.Framework = 'auto'`. You can explicitly use `'qbcore'` or `'qbox'` if required.
6. Start the framework and qb-inventory before this resource.

Example QBCore order:

```cfg
ensure ox_lib
ensure qb-core
ensure qb-inventory
ensure xsound
ensure hichchi_headphones
```

For Qbox, start your normal Qbox resources before `hichchi_headphones`.

## Automatic Detection

Default configuration:

```lua
Config.Inventory = 'auto'
Config.Framework = 'auto'
```

Inventory selection:

1. ox_inventory if started
2. qb-inventory if ox_inventory is not started

Framework selection for qb-inventory:

1. qbx_core if started
2. qb-core if started

If both inventories are installed and running, set `Config.Inventory` manually if you want qb-inventory instead of ox_inventory.

## Testing

Give yourself `hichchi_headphone` using your server's normal item command, then use it from the inventory.

The optional testing command is enabled by default:

```text
/headphones
```

Set `Config.EnableCommand = false` for item-only production use.

## Supported URLs

- Standard YouTube video URLs
- YouTube playlist URLs
- YouTube Mix URLs
- Direct MP3/audio URLs
- Compatible radio and stream URLs

## Notes

- The headphones item is not consumed when used.
- Private, age-restricted, region-blocked, or embed-disabled YouTube media may not play.
- YouTube playback requires the player's client to access YouTube.
- Direct audio and radio URLs use `xsound`.
- Do not rename the resource unless you also update the ox_inventory client export reference.
- qb-inventory is designed for the QBCore family; ESX installations should use ox_inventory.
