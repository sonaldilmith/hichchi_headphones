-- Add this entry inside ox_inventory/data/items.lua.
-- The image file must be named hichchi_headphone.png.

['hichchi_headphone'] = {
    label = 'Headphones',
    weight = 250,
    stack = false,
    close = true,
    consume = 0,
    description = 'Wireless headphones for playing personal music and streams.',
    client = {
        export = 'hichchi_headphones.useHeadphones'
    }
},
