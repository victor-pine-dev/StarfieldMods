ScriptName SE_PhysicalKioskScript Extends ObjectReference
{Activates the Trade Guild Broker Desk OS when the player uses the deployed Exchange Kiosk.}

SE_ExchangeQuestScript Property SE_ExchangeQuest Auto Const

Event OnActivate(ObjectReference akActionRef)
    Actor p = Game.GetPlayer()
    If akActionRef == p && SE_ExchangeQuest != None
        SE_ExchangeQuest.OpenBrokerOS(p)
    EndIf
EndEvent
