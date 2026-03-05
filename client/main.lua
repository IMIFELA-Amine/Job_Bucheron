-- 1. GESTION DES BLIPS (Point sur la carte) 📍
function CreerBlipsMetier()
    local donneesJoueur = ESX.GetPlayerData()
    
    -- On vérifie si le joueur est bien bûcheron avant de créer
    if donneesJoueur.job and donneesJoueur.job.name == 'lumberjack' then
        
        -- Blip pour le Vendeur
        local blipVente = AddBlipForCoord(Config.VendeurPNJ.position)
        SetBlipSprite(blipVente, 272)
        SetBlipColour(blipVente, 21)
        SetBlipScale(blipVente, 0.8)
        SetBlipAsShortRange(blipVente, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Vente de bois")
        EndTextCommandSetBlipName(blipVente)

        -- Blips pour les zones de récolte (Arbres)
        for i = 1, #Config.ZonesRecolte do 
            local bliparbre = AddBlipForCoord(Config.ZonesRecolte[i])
            SetBlipSprite(bliparbre, 237) -- Icône d'arbre 🌲
            SetBlipColour(bliparbre, 21)
            SetBlipScale(bliparbre, 0.7)
            SetBlipAsShortRange(bliparbre, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("Zone de coupe")
            EndTextCommandSetBlipName(bliparbre)
        end
    end
end

-- On lance la création des blips au démarrage du script
Citizen.CreateThread(function()
    while ESX.GetPlayerData().job == nil do Wait(100) end -- Attente que ESX soit prêt
    CreerBlipsMetier()
end)

-- 2. BOUCLE PRINCIPALE (Marqueurs et Actions) 🔁
Citizen.CreateThread(function()
    while true do
        local tempsAttente = 1000 
        local joueurPos = GetEntityCoords(PlayerPedId()) 
        local donneesJoueur = ESX.GetPlayerData()

        -- Condition : Seuls les bûcherons voient et agissent
        if donneesJoueur.job and donneesJoueur.job.name == 'lumberjack' then
            
            -- Gestion des Arbres
            for i = 1, #Config.ZonesRecolte do
                local distanceArbre = #(joueurPos - Config.ZonesRecolte[i])

                if distanceArbre < 10.0 then
                    tempsAttente = 0
                    DrawMarker(1, Config.ZonesRecolte[i].x, Config.ZonesRecolte[i].y, Config.ZonesRecolte[i].z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.5, 1.5, 1.0, 255, 0, 0, 100, false, true, 2, false, nil, nil, false)
                    
                    if distanceArbre < 2.0 then
                        ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour couper du bois")
                        if IsControlJustReleased(0, 38) then 
                            CommencerCoupe()
                        end
                    end
                end
            end

            -- Gestion de la Vente (PNJ)
            local distanceVente = #(joueurPos - Config.VendeurPNJ.position)
            if distanceVente < 3.0 then
                tempsAttente = 0
                if distanceVente < 1.5 then
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour vendre le bois")
                    if IsControlJustReleased(0, 38) then
                        TriggerServerEvent('bucheron:vendreBois')
                    end
                end
            end
        end

        Citizen.Wait(tempsAttente) 
    end
end)

-- 3. APPARITION DU PNJ VENDEUR 🧑‍🌾
Citizen.CreateThread(function()
    local hash = GetHashKey(Config.VendeurPNJ.modele)
    RequestModel(hash)
    while not HasModelLoaded(hash) do Wait(10) end

    local vendeur = CreatePed(4, hash, Config.VendeurPNJ.position.x, Config.VendeurPNJ.position.y, Config.VendeurPNJ.position.z - 1.0, Config.VendeurPNJ.heading, false, true)
    
    FreezeEntityPosition(vendeur, true)
    SetEntityInvincible(vendeur, true)
    SetBlockingOfNonTemporaryEvents(vendeur, true)
end)

-- 4. FONCTION DE COUPE (Animation et Barre) 🪓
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