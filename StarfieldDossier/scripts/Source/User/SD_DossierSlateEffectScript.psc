ScriptName SD_DossierSlateEffectScript Extends ActiveMagicEffect
{Fired when activating SD_PersonalDossierSlate from Aid inventory. Re-adds the slate silently so it is reusable and opens the Personal Dossier menu.}

Group RequiredForms
    SD_DossierQuestScript Property SD_DossierQuest Auto Const
    Potion Property SD_PersonalDossierSlate Auto Const
EndGroup

Event OnEffectStart(ObjectReference akTarget, Actor akCaster, MagicEffect akBaseEffect, float afMagnitude, float afDuration)
    Actor player = Game.GetPlayer()
    If akTarget != player
        Return
    EndIf

    If SD_PersonalDossierSlate != None
        player.AddItem(SD_PersonalDossierSlate, 1, true)
    ElseIf SD_DossierQuest != None && SD_DossierQuest.SD_PersonalDossierSlate != None
        player.AddItem(SD_DossierQuest.SD_PersonalDossierSlate, 1, true)
    EndIf

    If SD_DossierQuest != None
        SD_DossierQuest.RequestOpenDossier(player)
    EndIf
EndEvent
