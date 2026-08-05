Node7WardrobeConfig = {}

Node7WardrobeConfig.Debug = false

-- Optional ACE gate for opening the wardrobe menu.
Node7WardrobeConfig.UseAcePermissions = false
Node7WardrobeConfig.RequiredAce = 'node7.wardrobe.use'
Node7WardrobeConfig.AdminAce = 'node7.wardrobe.admin'

Node7WardrobeConfig.MainCommand = 'wardrobe'
Node7WardrobeConfig.NotifyTitle = 'Wardrobe'
Node7WardrobeConfig.MaxOutfitNameLength = 64

-- Reapply paid barber data after an outfit finishes rebuilding the MetaPed.
-- The barber resource remains optional.
Node7WardrobeConfig.RestoreBarberAfterEquip = true
