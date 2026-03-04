-- CREATION ZONES POUR COUPER LE BOIS
for i = 1, #Config.ZonesRecolte do
    exports.ox_target:addSphereZone({
        coords = Config.ZonesRecolte[i],
        radius = 2.0,
        options = {
            {
                name = 'arbre_' .. i,
                icon = 'fa-solid fa-tree',
                label = 'Couper du bois',
                onSelect = function()
                    local donneesJoueur = ESX.GetPlayerData()

                    if donneesJoueur.job.name == 'lumberjack' then
                        CommencerCoupe()
                    else 
                        lib.notify({ title = 'Erreur', description = 'tu n\'est pas bucheron .', type = 'error' })
                    end
                end
            }
        }
    })
end

-- CREATION ZONE POUR VENDRE LE BOIS
exports.ox_target:addSphereZone({
    coords = Config.PointDeVente,
    radius = 1.5,
    options = {
        {
            name = 'vendre_bois',
            icon = 'fa-solid fa-money-bill',
            label = 'Vendre son bois',
            onSelect = function()
                local donneesJoueur = ESX.GetPlayerData()

                if donneesJoueur.job.name == 'lumberjack' then
                    TriggerServerEvent('bucheron:vendreBois')
                else 
                    lib.notify({ title = 'Erreur', description = 'tu n\'est pas bucheron .', type = 'error' })
                end
            end
        }
    }
})

-- FONCTION D'ANIMATION
function CommencerCoupe()
    if lib.progressBar({
        duration = 5000, 
        label = 'Coupe de l\'arbre...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true },
        anim = {
            dict = 'melee@hatchet@streamed_core', 
            clip = 'plyr_front_takedown' 
        }
    }) then
        TriggerServerEvent('bucheron:donnerBois')
    else
        lib.notify({ title = 'Annulé', description = 'Tu as arrêté de couper.', type = 'error' })
    end
end