RegisterNetEvent('bucheron:donnerBois')
AddEventHandler('bucheron:donnerBois', function()
    local idDuJoueur = source 
    local xPlayer = ESX.GetPlayerFromId(idDuJoueur) 

    if xPlayer.job.name == 'lumberjack' then

        local quantite = math.random(2, 4)

        xPlayer.addInventoryItem('wood', quantite)
        TriggerClientEvent('ox_lib:notify', idDuJoueur, {type = 'success', description = 'Tu as coupé ' .. quantite .. ' bûches !'})
        
    end
end)

RegisterNetEvent('bucheron:vendreBois')
AddEventHandler('bucheron:vendreBois', function()
    local idDuJoueur = source 
    local xPlayer = ESX.GetPlayerFromId(idDuJoueur) 

    if xPlayer.job.name == 'lumberjack' then

        local wood = xPlayer.getInventoryItem('wood').count
        local montant = wood * Config.PrixBois

        xPlayer.addMoney(montant)
        xPlayer.removeInventoryItem('wood', wood)
        TriggerClientEvent('ox_lib:notify', idDuJoueur, {type = 'success', description = 'Tu as reçu ' .. montant .. ' $ !'})
    end


end)


RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    -- Le code ici s'exécute dès que le métier change ! 🚩
    -- 'job' contient les nouvelles infos (nom, grade, etc.)
    
    -- 1. On commence par supprimer les anciens blips pour ne pas les doubler
    -- (Il faudra ajouter une logique de suppression)

    -- 2. On relance la création
    CreerBlipsMetier()
end)