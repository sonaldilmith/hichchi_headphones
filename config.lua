Config = {}

-- Inventory adapter: 'auto', 'ox', or 'qb'
-- auto prefers ox_inventory when it is running, otherwise qb-inventory.
Config.Inventory = 'auto'

-- Framework adapter used only when qb-inventory is selected: 'auto', 'qbox', or 'qbcore'
-- ESX servers should use ox_inventory; qb-inventory is a QBCore-family inventory.
Config.Framework = 'auto'

-- Inventory item name
Config.ItemName = 'hichchi_headphone'

-- Default headphone volume. Value must be 0.0 to 1.0
Config.DefaultVolume = 0.3

-- Allow /headphones command for testing without using the item
Config.EnableCommand = true
Config.Command = 'headphones'

-- YouTube playlist / mix support
-- When true, YouTube playlist URLs and YouTube Mix URLs will use the built-in NUI YouTube player.
Config.EnableYoutubePlaylistSupport = true

-- Also use the built-in NUI player for normal single YouTube videos.
-- Direct mp3/radio/stream URLs still use xsound.
Config.UseNuiForSingleYoutube = true

-- When a playlist/mix reaches the end, try to continue to the next track.
Config.AutoNextPlaylist = true

-- Try to loop playlist/mix playback instead of stopping at the end.
Config.LoopPlaylist = true

-- Menu text
Config.Text = {
    MenuTitle = 'Headphones Control',
    PlayTitle = 'Play Music',
    PlayDesc = 'Enter a URL',
    VolumeTitle = 'Change Volume',
    VolumeDesc = 'Adjust headphone volume',
    PauseTitle = 'Pause / Resume',
    PauseDesc = 'Pause or resume current music',
    StopTitle = 'Stop Music',
    StopDesc = 'Stop the current music',
    UrlInputTitle = 'Song Selection',
    UrlInputLabel = 'YouTube / Playlist / Mix / Stream URL',
    VolumeInputTitle = 'Headphone Volume',
    VolumeInputLabel = 'Volume',
    NoUrl = 'No URL entered.',
    Started = 'Music started.',
    YoutubeStarted = 'YouTube music started.',
    PlaylistStarted = 'YouTube playlist/mix started. It will continue song by song.',
    Stopped = 'Music stopped.',
    NothingPlaying = 'No music is currently playing.',
    Paused = 'Music paused.',
    Resumed = 'Music resumed.',
    VolumeChanged = 'Volume changed.',
    InventoryCheckFailed = 'Could not use this item from inventory.',
    YoutubeUnavailable = 'YouTube player is not available yet. Try again in a few seconds.'
}
