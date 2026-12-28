ScriptName SE_ExchangeSlateEffectScript Extends ActiveMagicEffect
{Fired when activating SE_ExchangeSlate from Aid or Favorites. Re-adds the slate silently so it is reusable and opens Galactic Commodity Exchange.}

Group RequiredForms
    SE_ExchangeQuestScript Property SE_ExchangeQuest Auto Const
    Potion Property SE_ExchangeSlate Auto Const
EndGroup

Event OnEffectStart(ObjectReference akTarget, Actor akCaster, MagicEffect akBaseEffect, float afMagnitude, float afDuration)
    Actor player = Game.GetPlayer()
    If akTarget != player
        Return
    EndIf

    If SE_ExchangeSlate != None
        player.AddItem(SE_ExchangeSlate, 1, true)
    ElseIf SE_ExchangeQuest != None && SE_ExchangeQuest.SE_ExchangeSlate != None
        player.AddItem(SE_ExchangeQuest.SE_ExchangeSlate, 1, true)
    EndIf

    If SE_ExchangeQuest != None
        SE_ExchangeQuest.RequestOpenExchange(player)
    EndIf
EndEvent
