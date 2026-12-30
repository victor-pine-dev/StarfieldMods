ScriptName SE_ExchangeQuestScript Extends Quest
{Dynamic Galactic Commodity Exchange across 8 star system hubs and 20 goods (12 custom regional Trade Crates + 8 vanilla resources). Zero SFSE.}

Group CoreForms
    Potion Property SE_ExchangeSlate Auto Const
    Message Property SE_Msg_ClassicMenu Auto Const
    MiscObject Property Credits001 Auto Const
    Keyword Property LocTypeStarSystem Auto Const
    Location[] Property HubLocations Auto Const
    Form[] Property CommodityForms Auto Const
EndGroup

Group TerminalUI
    Form Property SE_Term_Constellation Auto Const
    Form Property SE_Term_UC Auto Const
    Form Property SE_Term_Ryujin Auto Const
    Form Property SE_Term_Freestar Auto Const
    Form Property SE_Term_NASA Auto Const
    Form Property SE_Term_CrimsonFleet Auto Const
    Form Property SE_Term_Slayton Auto Const
EndGroup

Group TokenLists
    Message[] Property ThemeTokens Auto Const
    Message[] Property HubTokens Auto Const
    Message[] Property GoodTokens Auto Const
    Message[] Property RankTokens Auto Const
    Message[] Property NewsTitleTokens Auto Const
    Message[] Property NewsDescTokens Auto Const
EndGroup

Group StatusTokens
    Message Property SE_Tok_HubNone Auto Const
    Message Property SE_Tok_TagCheap Auto Const
    Message Property SE_Tok_TagHigh Auto Const
    Message Property SE_Tok_TagSurge Auto Const
    Message Property SE_Tok_TagFair Auto Const
    Message Property SE_Tok_CharterOn Auto Const
    Message Property SE_Tok_CharterOff Auto Const
    Message Property SE_Tok_DockReady Auto Const
    Message Property SE_Tok_DockRemote Auto Const
    Message Property SE_Tok_None Auto Const
    Message Property SE_Tok_Yes Auto Const
    Message Property SE_Tok_NoContract Auto Const
    Message Property SE_Tok_MsgReady Auto Const
    Message Property SE_Tok_MsgNotInHub Auto Const
    Message Property SE_Tok_MsgNoShip Auto Const
    Message Property SE_Tok_MsgNoCreds Auto Const
    Message Property SE_Tok_MsgNoCargo Auto Const
    Message Property SE_Tok_MsgNoStock Auto Const
    Message Property SE_Tok_MsgBought Auto Const
    Message Property SE_Tok_MsgSold Auto Const
    Message Property SE_Tok_MsgNoneOwned Auto Const
    Message Property SE_Tok_MsgQuickSold Auto Const
    Message Property SE_Tok_MsgNoCrates Auto Const
    Message Property SE_Tok_MsgConAccepted Auto Const
    Message Property SE_Tok_MsgConDelivered Auto Const
    Message Property SE_Tok_MsgConWrongHub Auto Const
    Message Property SE_Tok_MsgConShort Auto Const
    Message Property SE_Tok_MsgConAbandoned Auto Const
    Message Property SE_Tok_MsgConRefreshed Auto Const
    Message Property SE_Tok_MsgCycleAdv Auto Const
    Message Property SE_Tok_MsgRefreshed Auto Const
    Message Property SE_Tok_MsgConBusy Auto Const
    Message Property SE_Tok_MsgConActive Auto Const
    Message Property SE_Tok_ThemeCrimson Auto Const
    Message Property SE_Tok_ThemeSlayton Auto Const
    Message Property SE_Tok_RiskOn Auto Const
    Message Property SE_Tok_RiskOff Auto Const
    Message Property SE_Tok_CharterNone Auto Const
    Message Property SE_Tok_CharterActive Auto Const
    Message Property SE_Tok_RoleSynNone Auto Const
    Message Property SE_Tok_MsgRiskToggled Auto Const
    Message Property SE_Tok_MsgCustomsFine Auto Const
    Message Property SE_Tok_MsgPirateCut Auto Const
EndGroup

Group EmpireGlobals
    GlobalVariable Property SE_Global_TraderRank Auto Const
    GlobalVariable Property SE_Global_NetProfit Auto Const
    GlobalVariable Property SE_Global_TotalTrades Auto Const
    GlobalVariable Property SE_Global_ContractsDone Auto Const
EndGroup

Group BrokerForms
    RefCollectionAlias Property SE_Alias_Broker Auto Const
    GlobalVariable Property SE_Global_GuildStage Auto Const
    Activator Property SE_PhysicalKiosk Auto Const
    ActorBase Property SE_NPC_Broker Auto Const
    Keyword Property SE_LinkKioskHome Auto Const
    Faction Property SE_BrokerFaction Auto Const
    Form Property SE_Term_Broker_Constellation Auto Const
    Form Property SE_Term_Broker_UC Auto Const
    Form Property SE_Term_Broker_Ryujin Auto Const
    Form Property SE_Term_Broker_Freestar Auto Const
    Form Property SE_Term_Broker_NASA Auto Const
    Form Property SE_Term_Broker_CrimsonFleet Auto Const
    Form Property SE_Term_Broker_Slayton Auto Const
EndGroup

Group BrokerTokens
    Message Property SE_Tok_KioskDeployed Auto Const
    Message Property SE_Tok_KioskPacked Auto Const
    Message Property SE_Tok_BrokerOn Auto Const
    Message Property SE_Tok_BrokerOff Auto Const
    Message Property SE_Tok_RumorReady Auto Const
    Message Property SE_Tok_RumorCool Auto Const
    Message Property SE_Tok_Op1 Auto Const
    Message Property SE_Tok_Op2 Auto Const
    Message Property SE_Tok_Op3 Auto Const
    Message Property SE_Tok_Op4 Auto Const
    Message Property SE_Tok_Op5 Auto Const
    Message Property SE_Tok_OpDoneAll Auto Const
    Message Property SE_Tok_RushUnlocked Auto Const
    Message Property SE_Tok_RushLocked Auto Const
    Message Property SE_Tok_RushActive Auto Const
    Message Property SE_Tok_RushNone Auto Const
    Message Property SE_Tok_MsgKioskDeployed Auto Const
    Message Property SE_Tok_MsgKioskPacked Auto Const
    Message Property SE_Tok_MsgBrokerToggled Auto Const
    Message Property SE_Tok_MsgRumorBought Auto Const
    Message Property SE_Tok_MsgRumorCool Auto Const
    Message Property SE_Tok_MsgOpClaimed Auto Const
    Message Property SE_Tok_MsgOpNotReady Auto Const
    Message Property SE_Tok_MsgRushLocked Auto Const
    Message Property SE_Tok_MsgRushAccepted Auto Const
    Message Property SE_Tok_MsgRushDelivered Auto Const
    Message Property SE_Tok_MsgRushAbandoned Auto Const
    Message Property SE_Tok_MsgRushRefreshed Auto Const
    Message Property SE_Tok_MsgRushBusy Auto Const
EndGroup

Group VisualCatalog
    Form Property SE_Furn_ExchangeCatalog Auto Const
    GlobalVariable[] Property TierGlobals Auto Const
EndGroup

Bool bSlateGranted = false
Bool bMarketInit = false
Int ThemeIndex = 6
Bool bUseClassicPopup = false
ObjectReference HiddenTerminalRef
Int HiddenTerminalTheme = -1
Int SelectedGood = 0
Int ViewHubIndex = 0
Int LastFeedbackCode = 0

; Split arrays to stay safely below Starfield Papyrus 128-element cap
Int[] StockCrates      ; 12 * 8 = 96
Int[] StockRes         ; 8 * 8 = 64
Int[] BaseMultCrates   ; 12 * 8 = 96
Int[] BaseMultRes      ; 8 * 8 = 64
Int[] BasePrices       ; 20
Float[] UnitWeights    ; 20
Int[] AvgCost          ; 20

Int NewsEvent = 0
Int CycleCount = 0

Int NetProfit = 0
Int TotalRevenue = 0
Int TotalTrades = 0
Int ContractsDone = 0

Int ActiveConGood = -1
Int ActiveConDest = 0
Int ActiveConQty = 0
Int ActiveConBonus = 0
Int ActiveConHours = 0
Int[] ConGood          ; 3
Int[] ConDest          ; 3
Int[] ConQty           ; 3
Int[] ConBonus         ; 3

Bool bTokensPrimed = false
Bool bCharterChecked = false
Bool bHasCharterCached = false
Int MarketStateVersion = 1
Int LastRoutesVersion = 0
Int LastHubSheetVersion = 0
Int LastHubSheetIdx = -1

Bool bEnableTradeRisk = true
Int CachedFRSites = 0
Int CachedFRRoleMask = 0
Int CachedFRGrowth = 0

; v1.4 Trade Guild Broker & Deployable Kiosk state (appended to preserve save layout)
ObjectReference HiddenBrokerRef
Int HiddenBrokerTheme = -1
Bool bBrokerTokensPrimed = false
ObjectReference DeployedKioskRef
ObjectReference DeployedBrokerRef
Bool bBrokerEnabled = true
Int GuildStage = 0
Int OpProfitTrades = 0
Int OpReliefDelivered = 0
Int OpShadowDelivered = 0
Float LastRumorGameTime = -10.0
Int RushConGood = -1
Int RushConDest = 0
Int RushConQty = 0
Int RushConBonus = 0
Int RushConHours = 0
Int RushRewardIdx = 14
Int RushRewardQty = 12
Int[] RushOfferGood
Int[] RushOfferDest
Int[] RushOfferQty
Int[] RushOfferBonus

; v1.5 3D Visual Commodity Catalog state (appended save-safely)
ObjectReference HiddenBenchRef
Bool bPendingCatalogOpen = false
Int PendingCatalogTicks = 0
Int[] CatalogBeforeInv
Int[] CatalogActivePrice
Int[] LastTopRouteGood

; ============================================================================
; Init, Save Reload & 24h Dynamic Market Simulation
; ============================================================================

Event OnQuestInit()
    EnsureInitialized()
    EnsureV14Initialized()
    EnsureStarterSlate()
    RegisterHooks()
    RefreshFrontierSynergy()
    SyncExchangeGlobals()
    SyncGuildObjectives()
    StartTimerGameTime(24.0, 1)
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    bTokensPrimed = false
    bBrokerTokensPrimed = false
    bCharterChecked = false
    LastRoutesVersion = 0
    LastHubSheetVersion = 0
    LastHubSheetIdx = -1
    EnsureInitialized()
    EnsureV14Initialized()
    EnsureStarterSlate()
    RegisterHooks()
    RefreshFrontierSynergy()
    SyncExchangeGlobals()
    SyncGuildObjectives()
    StartTimer(1.5, 9)
EndEvent

Event Actor.OnLocationChange(Actor akSender, Location akOldLoc, Location akNewLoc)
    StartTimer(1.5, 9)
EndEvent

Function PreWarmHiddenTerminals()
    Actor p = Game.GetPlayer()
    If p == None || Utility.IsGameMenuPaused()
        Return
    EndIf
    Cell pCell = p.GetParentCell()
    If pCell == None
        Return
    EndIf
    If HiddenTerminalRef != None && (HiddenTerminalRef.IsDisabled() || !HiddenTerminalRef.Is3DLoaded() || HiddenTerminalRef.GetParentCell() != pCell || HiddenTerminalRef.GetDistance(p) > 150.0)
        HiddenTerminalRef.MoveTo(p, 0.0, 0.0, -0.4, false)
        HiddenTerminalRef.SetScale(0.001)
        HiddenTerminalRef.EnableNoWait(false)
    EndIf
    If HiddenBrokerRef != None && (HiddenBrokerRef.IsDisabled() || !HiddenBrokerRef.Is3DLoaded() || HiddenBrokerRef.GetParentCell() != pCell || HiddenBrokerRef.GetDistance(p) > 150.0)
        HiddenBrokerRef.MoveTo(p, 0.0, 0.0, -0.4, false)
        HiddenBrokerRef.SetScale(0.001)
        HiddenBrokerRef.EnableNoWait(false)
    EndIf
EndFunction

Function RegisterHooks()
    Actor p = Game.GetPlayer()
    If p != None
        RegisterForRemoteEvent(p, "OnPlayerLoadGame")
        RegisterForRemoteEvent(p, "OnLocationChange")
    EndIf
    If HiddenTerminalRef != None
        RegisterForRemoteEvent(HiddenTerminalRef, "OnTerminalMenuItemRun")
    EndIf
    If HiddenBrokerRef != None
        RegisterForRemoteEvent(HiddenBrokerRef, "OnTerminalMenuItemRun")
    EndIf
    If DeployedBrokerRef != None
        RegisterForRemoteEvent(DeployedBrokerRef, "OnActivate")
    EndIf
EndFunction

Function EnsureStarterSlate()
    If bSlateGranted
        Return
    EndIf
    Actor p = Game.GetPlayer()
    If p == None || SE_ExchangeSlate == None
        Return
    EndIf
    p.AddItem(SE_ExchangeSlate, 1, true)
    bSlateGranted = true
    Debug.Notification("Starfield Exchange: Galactic Exchange Slate added to Aid (bind to Favorites for instant open).")
EndFunction

Function EnsureInitialized()
    If bMarketInit && StockCrates != None && StockCrates.Length == 96 && StockRes != None && StockRes.Length == 64 && BasePrices != None && BasePrices.Length == 20
        Return
    EndIf

    BasePrices = new Int[20]
    BasePrices[0] = 1600  ; Bio-MedTech Pallet
    BasePrices[1] = 1800  ; Luxury Consumer Crate
    BasePrices[2] = 950   ; Refined Ore Pallet
    BasePrices[3] = 1250  ; Heavy Mining Alloys
    BasePrices[4] = 850   ; Agri-Provisions Crate
    BasePrices[5] = 1500  ; Frontier Munitions Crate
    BasePrices[6] = 2400  ; Neon Cybernetics Crate
    BasePrices[7] = 1950  ; Synthetic Compounds Crate
    BasePrices[8] = 1700  ; Starship Hull Alloys
    BasePrices[9] = 1450  ; Exotic Resort Spirits
    BasePrices[10] = 2800 ; Black-Market Tech Crate
    BasePrices[11] = 2150 ; Staryard Precision Optics
    BasePrices[12] = 20   ; Iron
    BasePrices[13] = 25   ; Aluminum
    BasePrices[14] = 60   ; Titanium
    BasePrices[15] = 55   ; Uranium
    BasePrices[16] = 35   ; Helium-3
    BasePrices[17] = 110  ; Zero Wire
    BasePrices[18] = 160  ; Tau Grade Rheostat
    BasePrices[19] = 1400 ; Vytinium Fuel Rod

    UnitWeights = new Float[20]
    UnitWeights[0] = 12.0
    UnitWeights[1] = 10.0
    UnitWeights[2] = 25.0
    UnitWeights[3] = 22.0
    UnitWeights[4] = 15.0
    UnitWeights[5] = 16.0
    UnitWeights[6] = 8.0
    UnitWeights[7] = 10.0
    UnitWeights[8] = 24.0
    UnitWeights[9] = 12.0
    UnitWeights[10] = 14.0
    UnitWeights[11] = 9.0
    UnitWeights[12] = 0.5
    UnitWeights[13] = 0.5
    UnitWeights[14] = 0.6
    UnitWeights[15] = 0.7
    UnitWeights[16] = 0.4
    UnitWeights[17] = 0.8
    UnitWeights[18] = 0.9
    UnitWeights[19] = 1.5

    AvgCost = new Int[20]
    StockCrates = new Int[96]
    StockRes = new Int[64]
    BaseMultCrates = new Int[96]
    BaseMultRes = new Int[64]

    ConGood = new Int[3]
    ConDest = new Int[3]
    ConQty = new Int[3]
    ConBonus = new Int[3]

    Int g = 0
    While g < 20
        Int h = 0
        While h < 8
            Int mult = ComputeRegionalMultiplier(g, h)
            SetBaseMult(g, h, mult)
            SetStock(g, h, ComputeTargetStock(g, h))
            h += 1
        EndWhile
        g += 1
    EndWhile

    NewsEvent = Utility.RandomInt(0, 9)
    RollContracts()
    bMarketInit = true
EndFunction

Int Function ComputeRegionalMultiplier(Int aiGood, Int aiHub)
    ; 0=AlphaCentauri, 1=Sol, 2=Cheyenne, 3=Volii, 4=Valo, 5=Porrima, 6=Kryx, 7=Narion
    ; Exports (~70%) and High Demand Imports (~130-145%)
    If aiGood == 0 ; Bio-MedTech Pallet
        If aiHub == 0
            Return 70
        ElseIf aiHub == 2 || aiHub == 6
            Return 135
        ElseIf aiHub == 1
            Return 125
        EndIf
    ElseIf aiGood == 1 ; Luxury Consumer Crate
        If aiHub == 0
            Return 72
        ElseIf aiHub == 5
            Return 140
        ElseIf aiHub == 3
            Return 130
        EndIf
    ElseIf aiGood == 2 ; Refined Ore Pallet
        If aiHub == 1
            Return 68
        ElseIf aiHub == 0 || aiHub == 4
            Return 135
        ElseIf aiHub == 7
            Return 130
        EndIf
    ElseIf aiGood == 3 ; Heavy Mining Alloys
        If aiHub == 1
            Return 70
        ElseIf aiHub == 4 || aiHub == 7
            Return 138
        EndIf
    ElseIf aiGood == 4 ; Agri-Provisions Crate
        If aiHub == 2
            Return 70
        ElseIf aiHub == 1 || aiHub == 5
            Return 132
        EndIf
    ElseIf aiGood == 5 ; Frontier Munitions Crate
        If aiHub == 2
            Return 72
        ElseIf aiHub == 6
            Return 142
        ElseIf aiHub == 1
            Return 125
        EndIf
    ElseIf aiGood == 6 ; Neon Cybernetics Crate
        If aiHub == 3
            Return 70
        ElseIf aiHub == 2 || aiHub == 6
            Return 136
        ElseIf aiHub == 0
            Return 128
        EndIf
    ElseIf aiGood == 7 ; Synthetic Compounds Crate
        If aiHub == 3
            Return 72
        ElseIf aiHub == 2 || aiHub == 5
            Return 134
        EndIf
    ElseIf aiGood == 8 ; Starship Hull Alloys
        If aiHub == 4
            Return 70
        ElseIf aiHub == 7
            Return 140
        ElseIf aiHub == 6
            Return 128
        EndIf
    ElseIf aiGood == 9 ; Exotic Resort Spirits
        If aiHub == 5
            Return 68
        ElseIf aiHub == 0 || aiHub == 3
            Return 138
        EndIf
    ElseIf aiGood == 10 ; Black-Market Tech Crate
        If aiHub == 6
            Return 66
        ElseIf aiHub == 3 || aiHub == 0
            Return 145
        EndIf
    ElseIf aiGood == 11 ; Staryard Precision Optics
        If aiHub == 7
            Return 70
        ElseIf aiHub == 3 || aiHub == 4
            Return 136
        EndIf
    ElseIf aiGood == 12 ; Iron
        If aiHub == 1
            Return 72
        ElseIf aiHub == 4 || aiHub == 7
            Return 130
        EndIf
    ElseIf aiGood == 13 ; Aluminum
        If aiHub == 1
            Return 75
        ElseIf aiHub == 4 || aiHub == 0
            Return 130
        EndIf
    ElseIf aiGood == 14 ; Titanium
        If aiHub == 6 || aiHub == 1
            Return 76
        ElseIf aiHub == 4 || aiHub == 7
            Return 135
        EndIf
    ElseIf aiGood == 15 ; Uranium
        If aiHub == 1
            Return 74
        ElseIf aiHub == 7 || aiHub == 3
            Return 134
        EndIf
    ElseIf aiGood == 16 ; Helium-3
        If aiHub == 1
            Return 70
        ElseIf aiHub == 0 || aiHub == 5
            Return 132
        EndIf
    ElseIf aiGood == 17 ; Zero Wire
        If aiHub == 7
            Return 76
        ElseIf aiHub == 3 || aiHub == 4
            Return 134
        EndIf
    ElseIf aiGood == 18 ; Tau Grade Rheostat
        If aiHub == 4
            Return 76
        ElseIf aiHub == 6 || aiHub == 7
            Return 136
        EndIf
    ElseIf aiGood == 19 ; Vytinium Fuel Rod
        If aiHub == 3
            Return 78
        ElseIf aiHub == 7 || aiHub == 0
            Return 135
        EndIf
    EndIf
    Return 96 + ((aiGood * 7 + aiHub * 11) % 10)
EndFunction

Int Function GetStock(Int aiGood, Int aiHub)
    If aiGood < 12
        Return StockCrates[aiGood * 8 + aiHub]
    EndIf
    Return StockRes[(aiGood - 12) * 8 + aiHub]
EndFunction

Function SetStock(Int aiGood, Int aiHub, Int aiVal)
    If aiVal < 0
        aiVal = 0
    EndIf
    If aiGood < 12
        StockCrates[aiGood * 8 + aiHub] = aiVal
    Else
        StockRes[(aiGood - 12) * 8 + aiHub] = aiVal
    EndIf
EndFunction

Int Function GetBaseMult(Int aiGood, Int aiHub)
    If aiGood < 12
        Return BaseMultCrates[aiGood * 8 + aiHub]
    EndIf
    Return BaseMultRes[(aiGood - 12) * 8 + aiHub]
EndFunction

Function SetBaseMult(Int aiGood, Int aiHub, Int aiVal)
    If aiGood < 12
        BaseMultCrates[aiGood * 8 + aiHub] = aiVal
    Else
        BaseMultRes[(aiGood - 12) * 8 + aiHub] = aiVal
    EndIf
EndFunction

Int Function GetTraderRank()
    If NetProfit >= 400000
        Return 4
    ElseIf NetProfit >= 150000
        Return 3
    ElseIf NetProfit >= 50000
        Return 2
    ElseIf NetProfit >= 15000
        Return 1
    EndIf
    Return 0
EndFunction

Int Function GetBrokerFeePct()
    Int r = GetTraderRank()
    Int fee = 6
    If r == 4
        fee = 0
    ElseIf r == 3
        fee = 1
    ElseIf r == 2
        fee = 2
    ElseIf r == 1
        fee = 4
    EndIf
    If HasFRRoleBit(2) ; Trade Depot synergy: -1% brokerage fee
        fee -= 1
    EndIf
    If GuildStage >= 2 ; Op 2 VIP Broker Fee Cut: -1% brokerage fee
        fee -= 1
    EndIf
    If fee < 0
        fee = 0
    EndIf
    Return fee
EndFunction

Int Function GetRankStockBonus()
    Int r = GetTraderRank()
    If r == 4
        Return 45
    ElseIf r == 3
        Return 30
    ElseIf r == 2
        Return 20
    ElseIf r == 1
        Return 10
    EndIf
    Return 0
EndFunction

Int Function ComputeTargetStock(Int aiGood, Int aiHub)
    Int bm = GetBaseMult(aiGood, aiHub)
    Int baseAmt = 30
    If aiGood >= 12
        baseAmt = 55
    EndIf
    If bm <= 78
        baseAmt += 25
    ElseIf bm >= 128
        baseAmt -= 8
    EndIf
    Return baseAmt + GetRankStockBonus()
EndFunction

Bool Function HasFrontierCharter()
    If !bCharterChecked
        bHasCharterCached = Game.IsPluginInstalled("FrontierRestoration.esm")
        bCharterChecked = true
    EndIf
    Return bHasCharterCached
EndFunction

Function SyncExchangeGlobals()
    If SE_Global_TraderRank != None
        SE_Global_TraderRank.SetValue(GetTraderRank() as Float)
    EndIf
    If SE_Global_NetProfit != None
        SE_Global_NetProfit.SetValue(NetProfit as Float)
    EndIf
    If SE_Global_TotalTrades != None
        SE_Global_TotalTrades.SetValue(TotalTrades as Float)
    EndIf
    If SE_Global_ContractsDone != None
        SE_Global_ContractsDone.SetValue(ContractsDone as Float)
    EndIf
    If SE_Global_GuildStage != None
        SE_Global_GuildStage.SetValue(GuildStage as Float)
    EndIf
EndFunction

Function RefreshFrontierSynergy()
    Int prevSites = CachedFRSites
    Int prevMask = CachedFRRoleMask
    Int prevGrowth = CachedFRGrowth

    If HasFrontierCharter()
        GlobalVariable gSites = Game.GetFormFromFile(0x000906, "FrontierRestoration.esm") as GlobalVariable
        GlobalVariable gMask = Game.GetFormFromFile(0x000907, "FrontierRestoration.esm") as GlobalVariable
        GlobalVariable gGrow = Game.GetFormFromFile(0x000908, "FrontierRestoration.esm") as GlobalVariable
        If gSites != None
            CachedFRSites = gSites.GetValueInt()
        Else
            CachedFRSites = 0
        EndIf
        If gMask != None
            CachedFRRoleMask = gMask.GetValueInt()
        Else
            CachedFRRoleMask = 0
        EndIf
        If gGrow != None
            CachedFRGrowth = gGrow.GetValueInt()
        Else
            CachedFRGrowth = 0
        EndIf
    Else
        CachedFRSites = 0
        CachedFRRoleMask = 0
        CachedFRGrowth = 0
    EndIf

    If CachedFRSites != prevSites || CachedFRRoleMask != prevMask || CachedFRGrowth != prevGrowth
        MarketStateVersion += 1
    EndIf
EndFunction

Int Function GetCharterSellBonusPct()
    Int pct = CachedFRSites * 2
    If pct > 12
        pct = 12
    ElseIf pct < 0
        pct = 0
    EndIf
    Return pct
EndFunction

Bool Function HasFRRoleBit(Int aiBit)
    If aiBit <= 0
        Return false
    EndIf
    Return ((CachedFRRoleMask / aiBit) % 2) == 1
EndFunction

Int Function GetRoleMarginBonusPct(Int aiGood)
    ; Mining (bit 1): Ore, Mining Alloys, Iron..He-3
    If HasFRRoleBit(1) && (aiGood == 2 || aiGood == 3 || (aiGood >= 12 && aiGood <= 16))
        Return 4
    EndIf
    ; Research (bit 4): MedTech, Cybernetics, Synths, Optics, Zero Wire, Rheostat, Vytinium
    If HasFRRoleBit(4) && (aiGood == 0 || aiGood == 6 || aiGood == 7 || aiGood == 11 || aiGood >= 17)
        Return 4
    EndIf
    ; Agri-Farm (bit 8): Provisions, Resort Spirits
    If HasFRRoleBit(8) && (aiGood == 4 || aiGood == 9)
        Return 4
    EndIf
    Return 0
EndFunction

Function ApplyTradeRisk(Actor akPlayer, Int aiGood, Int aiHub, Int aiTradeValue)
    If !bEnableTradeRisk || akPlayer == None || Credits001 == None || aiTradeValue <= 0
        Return
    EndIf

    ; Case 1: Lawful-hub Customs Inspection on Black-Market Tech
    Int customsChance = 35
    If GuildStage >= 4 ; Op 4 Smuggler's Bypass
        customsChance = 17
    EndIf
    If aiGood == 10 && aiHub != 6 && Utility.RandomInt(1, 100) <= customsChance
        Int fine = (aiTradeValue * 12) / 100
        Int avail = akPlayer.GetItemCount(Credits001)
        If fine > avail
            fine = avail
        EndIf
        If fine > 0
            akPlayer.RemoveItem(Credits001, fine, false)
            NetProfit -= fine
        EndIf
        LastFeedbackCode = 21
        Debug.Notification("Customs Inspection! Paid " + fine + " cr contraband clearance fine (toggle Risk in Settings).")
        Return
    EndIf

    ; Case 2: Pirate Transit Cut on high-value (>= 8000 cr) or Kryx runs
    If (aiTradeValue >= 8000 || aiHub == 6) && Utility.RandomInt(1, 100) <= 25
        If CachedFRSites >= 3
            Debug.Notification("Frontier Security Patrol escorted your high-value cargo safely past pirates!")
            Return
        EndIf
        Int cut = (aiTradeValue * 10) / 100
        Int availP = akPlayer.GetItemCount(Credits001)
        If cut > availP
            cut = availP
        EndIf
        If cut > 0
            akPlayer.RemoveItem(Credits001, cut, false)
            NetProfit -= cut
        EndIf
        LastFeedbackCode = 22
        Debug.Notification("Pirate Intercept! Paid " + cut + " cr emergency transit cut (3+ Frontier bases secure lanes).")
    EndIf
EndFunction

Int Function GetNewsDeltaPct(Int aiGood, Int aiHub)
    If NewsEvent == 1 && aiHub == 1 && (aiGood == 16 || aiGood == 15)
        Return 40
    ElseIf NewsEvent == 2 && aiHub == 0
        If aiGood == 9
            Return 40
        ElseIf aiGood == 0
            Return -30
        EndIf
    ElseIf NewsEvent == 3 && aiHub == 2 && (aiGood == 0 || aiGood == 7)
        Return 40
    ElseIf NewsEvent == 4 && aiHub == 3
        If aiGood == 11 || aiGood == 17
            Return 40
        ElseIf aiGood == 6
            Return -28
        EndIf
    ElseIf NewsEvent == 5 && aiHub == 4
        If aiGood == 3 || aiGood == 14
            Return 40
        ElseIf aiGood == 8
            Return -28
        EndIf
    ElseIf NewsEvent == 6 && aiHub == 5 && (aiGood == 1 || aiGood == 4)
        Return 40
    ElseIf NewsEvent == 7 && aiHub == 6 && (aiGood == 5 || aiGood == 18)
        Return 40
    ElseIf NewsEvent == 8 && aiHub == 7 && (aiGood == 8 || aiGood == 19)
        Return 40
    ElseIf NewsEvent == 9 && aiHub == 1 && (aiGood == 2 || aiGood == 12 || aiGood == 13)
        Return -30
    EndIf
    Return 0
EndFunction

Int Function GetMidPrice(Int aiGood, Int aiHub)
    Int baseP = BasePrices[aiGood]
    Int bm = GetBaseMult(aiGood, aiHub)
    Int newsPct = GetNewsDeltaPct(aiGood, aiHub)

    ; Supply/demand elasticity based on ratio vs target stock
    Int tgt = ComputeTargetStock(aiGood, aiHub)
    If tgt < 10
        tgt = 10
    EndIf
    Int cur = GetStock(aiGood, aiHub)
    Int stockDiffPct = ((tgt - cur) * 28) / tgt
    If stockDiffPct > 35
        stockDiffPct = 35
    ElseIf stockDiffPct < -25
        stockDiffPct = -25
    EndIf

    Int totalMult = bm + newsPct + stockDiffPct
    If totalMult < 45
        totalMult = 45
    ElseIf totalMult > 220
        totalMult = 220
    EndIf

    Int price = (baseP * totalMult) / 100
    If price < 5
        price = 5
    EndIf
    Return price
EndFunction

Int Function GetBuyPrice(Int aiGood, Int aiHub)
    Int mid = GetMidPrice(aiGood, aiHub)
    Int fee = GetBrokerFeePct()
    Int roleBonus = GetRoleMarginBonusPct(aiGood)
    Int mult = 100 + fee - roleBonus
    If mult < 50
        mult = 50
    EndIf
    Int pr = (mid * mult) / 100
    If pr < 5
        pr = 5
    EndIf
    Return pr
EndFunction

Int Function GetSellPrice(Int aiGood, Int aiHub)
    Int mid = GetMidPrice(aiGood, aiHub)
    Int fee = GetBrokerFeePct()
    Int charterBonus = GetCharterSellBonusPct()
    Int roleBonus = GetRoleMarginBonusPct(aiGood)
    Int guildBonus = GetGuildMasterBonusPct()
    Int pr = (mid * (100 - fee + charterBonus + roleBonus + guildBonus)) / 100
    If pr < 4
        pr = 4
    EndIf
    Return pr
EndFunction

Event OnTimerGameTime(Int aiTimerID)
    If aiTimerID == 1
        AdvanceMarketCycle()
        StartTimerGameTime(24.0, 1)
    EndIf
EndEvent

Function AdvanceMarketCycle()
    EnsureInitialized()
    CycleCount += 1
    MarketStateVersion += 1

    Int g = 0
    While g < 20
        Int h = 0
        While h < 8
            Int tgt = ComputeTargetStock(g, h)
            Int cur = GetStock(g, h)
            Int diff = tgt - cur
            Int stepAmt = (diff * 35) / 100
            If stepAmt == 0 && diff != 0
                If diff > 0
                    stepAmt = 1
                Else
                    stepAmt = -1
                EndIf
            EndIf
            SetStock(g, h, cur + stepAmt)
            h += 1
        EndWhile
        g += 1
    EndWhile

    If (CycleCount % 2) == 0
        NewsEvent = Utility.RandomInt(0, 9)
        Debug.Notification("Galactic Exchange News updated! Open your Exchange Slate for new trade surges.")
    EndIf

    If ActiveConGood >= 0
        ActiveConHours -= 24
        If ActiveConHours <= 0
            ActiveConGood = -1
            ActiveConHours = 0
            Debug.Notification("Galactic Exchange: Active Haul Contract expired.")
        EndIf
    EndIf

    If RushConGood >= 0
        RushConHours -= 24
        If RushConHours <= 0
            RushConGood = -1
            RushConHours = 0
            SetObjectiveDisplayed(60, false)
            Debug.Notification("Trade Guild: Active High-Stakes Rush Contract expired.")
        EndIf
    EndIf
EndFunction

; ============================================================================
; Location Detection & Cargo Helpers
; ============================================================================

Int Function DetectCurrentHubIndex(Actor akPlayer)
    If HubLocations == None || HubLocations.Length == 0
        Return -1
    EndIf
    SpaceshipReference home = Game.GetPlayerHomeSpaceShip()
    Location pLoc = None
    If akPlayer != None
        pLoc = akPlayer.GetCurrentLocation()
    EndIf
    Location sLoc = None
    If home != None
        sLoc = home.GetCurrentLocation()
    EndIf

    Int h = 0
    While h < HubLocations.Length && h < 8
        Location hub = HubLocations[h]
        If hub != None
            If akPlayer != None && akPlayer.IsInLocation(hub)
                Return h
            EndIf
            If home != None && home.IsInLocation(hub)
                Return h
            EndIf
            If pLoc != None && LocTypeStarSystem != None && pLoc.IsSameLocation(hub, LocTypeStarSystem)
                Return h
            EndIf
            If sLoc != None && LocTypeStarSystem != None && sLoc.IsSameLocation(hub, LocTypeStarSystem)
                Return h
            EndIf
        EndIf
        h += 1
    EndWhile
    Return -1
EndFunction

Int Function GetOwnedCountFast(Int aiGood, Actor akPlayer, SpaceshipReference akHome)
    If CommodityForms == None || aiGood < 0 || aiGood >= CommodityForms.Length
        Return 0
    EndIf
    Form f = CommodityForms[aiGood]
    If f == None
        Return 0
    EndIf
    Int cnt = 0
    If akHome != None
        cnt += akHome.GetItemCount(f)
    EndIf
    If akPlayer != None
        cnt += akPlayer.GetItemCount(f)
    EndIf
    Return cnt
EndFunction

Int Function GetOwnedCount(Int aiGood, Actor akPlayer)
    Return GetOwnedCountFast(aiGood, akPlayer, Game.GetPlayerHomeSpaceShip())
EndFunction

Int Function GetShipCrateCount(Int aiGood)
    If CommodityForms == None || aiGood < 0 || aiGood >= CommodityForms.Length
        Return 0
    EndIf
    Form f = CommodityForms[aiGood]
    SpaceshipReference home = Game.GetPlayerHomeSpaceShip()
    If f == None || home == None
        Return 0
    EndIf
    Return home.GetItemCount(f)
EndFunction

; ============================================================================
; Trading Operations (Direct with Home Ship Cargo Hold)
; ============================================================================

Function BuyCommodity(Int aiGood, Int aiQty, Actor akPlayer)
    Int hub = DetectCurrentHubIndex(akPlayer)
    If hub < 0
        LastFeedbackCode = 1 ; NotInHub
        Debug.Notification("Fly into one of the 8 hub star systems (orbit or landed) to buy cargo.")
        Return
    EndIf
    SpaceshipReference home = Game.GetPlayerHomeSpaceShip()
    If home == None
        LastFeedbackCode = 2 ; NoShip
        Debug.Notification("No Home Ship detected!")
        Return
    EndIf
    Form itemForm = CommodityForms[aiGood]
    If itemForm == None
        Return
    EndIf

    Int stk = GetStock(aiGood, hub)
    If stk <= 0
        LastFeedbackCode = 5 ; NoStock
        Return
    EndIf

    Int unitPrice = GetBuyPrice(aiGood, hub)
    Int credits = akPlayer.GetItemCount(Credits001)
    Float freeKg = home.GetShipMaxCargoWeight() - home.GetWeightInContainer()
    If freeKg < 0.0
        freeKg = 0.0
    EndIf
    Float wt = UnitWeights[aiGood]
    If wt < 0.1
        wt = 0.1
    EndIf

    Int maxByCargo = (freeKg / wt) as Int
    Int maxByCreds = credits / unitPrice
    Int qty = aiQty
    If qty <= 0 ; Buy Max
        qty = stk
    EndIf
    If qty > stk
        qty = stk
    EndIf
    If qty > maxByCargo
        qty = maxByCargo
    EndIf
    If qty > maxByCreds
        qty = maxByCreds
    EndIf

    If maxByCargo <= 0
        LastFeedbackCode = 4 ; NoCargo
        Debug.Notification("Not enough free Cargo space in your Home Ship Hold.")
        Return
    EndIf
    If maxByCreds <= 0
        LastFeedbackCode = 3 ; NoCreds
        Debug.Notification("Not enough Credits for this purchase.")
        Return
    EndIf
    If qty <= 0
        LastFeedbackCode = 5
        Return
    EndIf

    Int prevOwn = GetOwnedCount(aiGood, akPlayer)
    Int totalCost = qty * unitPrice
    akPlayer.RemoveItem(Credits001, totalCost, false)
    home.AddItem(itemForm, qty, false)
    SetStock(aiGood, hub, stk - qty)

    ; Weighted average buy cost
    Int newOwn = prevOwn + qty
    If newOwn > 0
        AvgCost[aiGood] = ((prevOwn * AvgCost[aiGood]) + totalCost) / newOwn
    EndIf
    TotalTrades += 1
    MarketStateVersion += 1
    LastFeedbackCode = 6 ; Bought
    Debug.Notification("Bought " + qty + "x unit(s) for " + totalCost + " cr (loaded to Home Ship Hold).")
    ApplyTradeRisk(akPlayer, aiGood, hub, totalCost)
    SyncExchangeGlobals()
EndFunction

Function SellCommodity(Int aiGood, Int aiQty, Actor akPlayer)
    Int hub = DetectCurrentHubIndex(akPlayer)
    If hub < 0
        LastFeedbackCode = 1 ; NotInHub
        Debug.Notification("Fly into one of the 8 hub star systems (orbit or landed) to sell cargo.")
        Return
    EndIf
    Form itemForm = CommodityForms[aiGood]
    If itemForm == None
        Return
    EndIf

    SpaceshipReference home = Game.GetPlayerHomeSpaceShip()
    Int shipOwn = 0
    If home != None
        shipOwn = home.GetItemCount(itemForm)
    EndIf
    Int invOwn = akPlayer.GetItemCount(itemForm)
    Int totalOwn = shipOwn + invOwn

    If totalOwn <= 0
        LastFeedbackCode = 8 ; NoneOwned
        Return
    EndIf

    Int qty = aiQty
    If qty <= 0 || qty > totalOwn
        qty = totalOwn
    EndIf

    Int fromShip = qty
    If fromShip > shipOwn
        fromShip = shipOwn
    EndIf
    Int fromInv = qty - fromShip

    If fromShip > 0 && home != None
        home.RemoveItem(itemForm, fromShip, false)
    EndIf
    If fromInv > 0
        akPlayer.RemoveItem(itemForm, fromInv, false)
    EndIf

    Int unitSell = GetSellPrice(aiGood, hub)
    Int payout = qty * unitSell
    akPlayer.AddItem(Credits001, payout, false)
    SetStock(aiGood, hub, GetStock(aiGood, hub) + qty)

    Int profit = payout - (qty * AvgCost[aiGood])
    NetProfit += profit
    TotalRevenue += payout
    TotalTrades += 1
    MarketStateVersion += 1
    If profit >= 2000
        OpProfitTrades += 1
    EndIf
    If (aiGood == 0 || aiGood == 4) && (GetBaseMult(aiGood, hub) >= 120 || GetNewsDeltaPct(aiGood, hub) >= 25)
        OpReliefDelivered += qty
    EndIf
    If aiGood == 10 && hub != 6
        OpShadowDelivered += qty
    EndIf
    If (totalOwn - qty) <= 0
        AvgCost[aiGood] = 0
    EndIf
    LastFeedbackCode = 7 ; Sold
    Debug.Notification("Sold " + qty + "x unit(s) for " + payout + " cr (Net: " + profit + " cr).")
    ApplyTradeRisk(akPlayer, aiGood, hub, payout)
    AutoCheckGuildOps(akPlayer)
    SyncExchangeGlobals()
EndFunction

Function QuickSellAllCrates(Actor akPlayer)
    Int hub = DetectCurrentHubIndex(akPlayer)
    If hub < 0
        LastFeedbackCode = 1
        Debug.Notification("Fly into one of the 8 hub star systems to quick-sell Trade Crates.")
        Return
    EndIf
    SpaceshipReference home = Game.GetPlayerHomeSpaceShip()
    If home == None
        LastFeedbackCode = 2
        Return
    EndIf

    Int totalCrates = 0
    Int totalPayout = 0
    Int totalProfit = 0
    Bool soldContraband = false
    Int g = 0
    While g < 12
        Form f = CommodityForms[g]
        If f != None
            Int cnt = home.GetItemCount(f)
            If cnt > 0
                home.RemoveItem(f, cnt, false)
                Int payout = cnt * GetSellPrice(g, hub)
                Int itemProf = payout - (cnt * AvgCost[g])
                totalPayout += payout
                totalProfit += itemProf
                totalCrates += cnt
                If g == 10
                    soldContraband = true
                    If hub != 6
                        OpShadowDelivered += cnt
                    EndIf
                EndIf
                If (g == 0 || g == 4) && (GetBaseMult(g, hub) >= 120 || GetNewsDeltaPct(g, hub) >= 25)
                    OpReliefDelivered += cnt
                EndIf
                SetStock(g, hub, GetStock(g, hub) + cnt)
                NetProfit += itemProf
                AvgCost[g] = 0
            EndIf
        EndIf
        g += 1
    EndWhile

    If totalCrates > 0
        akPlayer.AddItem(Credits001, totalPayout, false)
        TotalRevenue += totalPayout
        TotalTrades += 1
        MarketStateVersion += 1
        If totalProfit >= 2000
            OpProfitTrades += 1
        EndIf
        LastFeedbackCode = 9 ; QuickSold
        Debug.Notification("Quick-sold " + totalCrates + " Trade Crate(s) for " + totalPayout + " cr!")
        Int riskGood = -1
        If soldContraband
            riskGood = 10
        EndIf
        ApplyTradeRisk(akPlayer, riskGood, hub, totalPayout)
        AutoCheckGuildOps(akPlayer)
        SyncExchangeGlobals()
    Else
        LastFeedbackCode = 10 ; NoCrates
    EndIf
EndFunction

; ============================================================================
; Bulk Haul Contracts
; ============================================================================

Function RollContracts()
    Int i = 0
    While i < 3
        Int g = Utility.RandomInt(0, 11)
        Int dest = Utility.RandomInt(0, 7)
        Int qty = Utility.RandomInt(3, 8)
        Int bonus = (qty * BasePrices[g]) / 3
        If bonus < 1200
            bonus = 1200
        EndIf
        ConGood[i] = g
        ConDest[i] = dest
        ConQty[i] = qty
        ConBonus[i] = bonus
        i += 1
    EndWhile
EndFunction

Function AcceptContract(Int aiIdx)
    If ActiveConGood >= 0
        LastFeedbackCode = 19 ; ConBusy
        Return
    EndIf
    If aiIdx < 0 || aiIdx > 2
        Return
    EndIf
    ActiveConGood = ConGood[aiIdx]
    ActiveConDest = ConDest[aiIdx]
    ActiveConQty = ConQty[aiIdx]
    ActiveConBonus = ConBonus[aiIdx]
    ActiveConHours = 72
    LastFeedbackCode = 11 ; ConAccepted
    Debug.Notification("Haul Contract accepted! Deliver " + ActiveConQty + " crate(s) within 72h in-game.")
EndFunction

Function DeliverActiveContract(Actor akPlayer)
    If ActiveConGood < 0
        LastFeedbackCode = 14
        Return
    EndIf
    Int hub = DetectCurrentHubIndex(akPlayer)
    If hub != ActiveConDest
        LastFeedbackCode = 13 ; WrongHub
        Debug.Notification("Fly to the contract's destination star system to deliver.")
        Return
    EndIf
    Int own = GetOwnedCount(ActiveConGood, akPlayer)
    If own < ActiveConQty
        LastFeedbackCode = 14 ; Short
        Debug.Notification("Missing required cargo units (" + own + " / " + ActiveConQty + ").")
        Return
    EndIf

    Form f = CommodityForms[ActiveConGood]
    SpaceshipReference home = Game.GetPlayerHomeSpaceShip()
    Int shipOwn = 0
    If home != None && f != None
        shipOwn = home.GetItemCount(f)
    EndIf
    Int fromShip = ActiveConQty
    If fromShip > shipOwn
        fromShip = shipOwn
    EndIf
    Int fromInv = ActiveConQty - fromShip
    If fromShip > 0 && home != None
        home.RemoveItem(f, fromShip, false)
    EndIf
    If fromInv > 0
        akPlayer.RemoveItem(f, fromInv, false)
    EndIf

    Int saleVal = ActiveConQty * GetSellPrice(ActiveConGood, hub)
    Int bonusPay = ActiveConBonus
    If GuildStage >= 5
        bonusPay = (bonusPay * 103) / 100
    EndIf
    Int totalPay = saleVal + bonusPay
    akPlayer.AddItem(Credits001, totalPay, false)
    NetProfit += bonusPay + (saleVal - (ActiveConQty * AvgCost[ActiveConGood]))
    TotalRevenue += totalPay
    ContractsDone += 1
    If (ActiveConGood == 0 || ActiveConGood == 4) && (GetBaseMult(ActiveConGood, hub) >= 120 || GetNewsDeltaPct(ActiveConGood, hub) >= 25)
        OpReliefDelivered += ActiveConQty
    EndIf
    MarketStateVersion += 1
    ActiveConGood = -1
    ActiveConHours = 0
    LastFeedbackCode = 12 ; ConDelivered
    Debug.Notification("Contract delivered! Earned " + totalPay + " cr (includes +" + bonusPay + " cr bonus)!")
    AutoCheckGuildOps(akPlayer)
    SyncExchangeGlobals()
EndFunction

; ============================================================================
; Instant Warm Full-Screen Terminal OS + Classic Fallback
; ============================================================================

Function RequestOpenExchange(Actor akPlayer)
    EnsureInitialized()
    If akPlayer == None
        Return
    EndIf

    If bUseClassicPopup || GetTerminalForm(ThemeIndex) == None
        OpenClassicMenu(akPlayer)
        Return
    EndIf

    If Utility.IsGameMenuPaused()
        Debug.Notification("Galactic Exchange ready - close Inventory to open! (Tip: Favorite it for instant open.)")
        StartTimer(0.05, 1)
    Else
        OpenTerminalOS(akPlayer)
    EndIf
EndFunction

Event OnTimer(Int aiTimerID)
    If aiTimerID == 1
        OpenTerminalOS(Game.GetPlayer())
    ElseIf aiTimerID == 2
        If !bPendingCatalogOpen
            PendingCatalogTicks = 0
            Return
        EndIf
        If Utility.IsGameMenuPaused()
            If PendingCatalogTicks < 120
                PendingCatalogTicks += 1
                StartTimer(0.15, 2)
                Return
            Else
                bPendingCatalogOpen = false
                PendingCatalogTicks = 0
                Return
            EndIf
        EndIf
        bPendingCatalogOpen = false
        PendingCatalogTicks = 0
        OpenVisualCatalog(Game.GetPlayer())
    ElseIf aiTimerID == 9
        PreWarmHiddenTerminals()
    EndIf
EndEvent

Form Function GetTerminalForm(Int aiTheme)
    If aiTheme == 1 && SE_Term_UC != None
        Return SE_Term_UC
    ElseIf aiTheme == 2 && SE_Term_Ryujin != None
        Return SE_Term_Ryujin
    ElseIf aiTheme == 3 && SE_Term_Freestar != None
        Return SE_Term_Freestar
    ElseIf aiTheme == 4 && SE_Term_NASA != None
        Return SE_Term_NASA
    ElseIf aiTheme == 5 && SE_Term_CrimsonFleet != None
        Return SE_Term_CrimsonFleet
    ElseIf aiTheme == 6 && SE_Term_Slayton != None
        Return SE_Term_Slayton
    EndIf
    Return SE_Term_Constellation
EndFunction

Function OpenTerminalOS(Actor akPlayer)
    If akPlayer == None
        Return
    EndIf
    Form termForm = GetTerminalForm(ThemeIndex)
    If termForm == None
        OpenClassicMenu(akPlayer)
        Return
    EndIf

    If HiddenTerminalRef != None && HiddenTerminalTheme != ThemeIndex
        UnregisterForRemoteEvent(HiddenTerminalRef, "OnTerminalMenuItemRun")
        HiddenTerminalRef.DisableNoWait(false)
        HiddenTerminalRef.Delete()
        HiddenTerminalRef = None
        bTokensPrimed = false
        LastRoutesVersion = 0
        LastHubSheetVersion = 0
        LastHubSheetIdx = -1
    EndIf

    Bool needsWarmup = false
    If HiddenTerminalRef == None
        HiddenTerminalRef = akPlayer.PlaceAtMe(termForm, 1, true, false, false)
        HiddenTerminalTheme = ThemeIndex
        needsWarmup = true
        If HiddenTerminalRef != None
            RegisterForRemoteEvent(HiddenTerminalRef, "OnTerminalMenuItemRun")
        EndIf
    EndIf

    If HiddenTerminalRef == None
        OpenClassicMenu(akPlayer)
        Return
    EndIf

    If needsWarmup || HiddenTerminalRef.IsDisabled() || !HiddenTerminalRef.Is3DLoaded() || HiddenTerminalRef.GetParentCell() != akPlayer.GetParentCell() || HiddenTerminalRef.GetDistance(akPlayer) > 150.0
        HiddenTerminalRef.MoveTo(akPlayer, 0.0, 0.0, -0.4, false)
        HiddenTerminalRef.SetScale(0.001)
        HiddenTerminalRef.EnableNoWait(false)
        If !HiddenTerminalRef.Is3DLoaded()
            HiddenTerminalRef.WaitFor3DLoad()
        EndIf
    EndIf

    Int hub = DetectCurrentHubIndex(akPlayer)
    SpaceshipReference home = Game.GetPlayerHomeSpaceShip()
    LastFeedbackCode = 0

    PopulateDesktopTokensFast(HiddenTerminalRef, akPlayer, hub, home)
    Bool ok = HiddenTerminalRef.Activate(akPlayer, true)
    If ok
        RefreshFrontierSynergy()
        PopulateSubpageOnlyFast(HiddenTerminalRef, akPlayer, hub, home)
        bTokensPrimed = true
    EndIf

    If !ok
        Debug.Notification("Exchange Terminal blocked here - opening Classic view.")
        OpenClassicMenu(akPlayer)
    EndIf
EndFunction

Function SetTok(ObjectReference t, String asKey, Message akMsg)
    If t != None && akMsg != None
        t.AddTextReplacementData(asKey, akMsg)
    EndIf
EndFunction

Message Function GetFeedbackMessage()
    If LastFeedbackCode == 1
        Return SE_Tok_MsgNotInHub
    ElseIf LastFeedbackCode == 2
        Return SE_Tok_MsgNoShip
    ElseIf LastFeedbackCode == 3
        Return SE_Tok_MsgNoCreds
    ElseIf LastFeedbackCode == 4
        Return SE_Tok_MsgNoCargo
    ElseIf LastFeedbackCode == 5
        Return SE_Tok_MsgNoStock
    ElseIf LastFeedbackCode == 6
        Return SE_Tok_MsgBought
    ElseIf LastFeedbackCode == 7
        Return SE_Tok_MsgSold
    ElseIf LastFeedbackCode == 8
        Return SE_Tok_MsgNoneOwned
    ElseIf LastFeedbackCode == 9
        Return SE_Tok_MsgQuickSold
    ElseIf LastFeedbackCode == 10
        Return SE_Tok_MsgNoCrates
    ElseIf LastFeedbackCode == 11
        Return SE_Tok_MsgConAccepted
    ElseIf LastFeedbackCode == 12
        Return SE_Tok_MsgConDelivered
    ElseIf LastFeedbackCode == 13
        Return SE_Tok_MsgConWrongHub
    ElseIf LastFeedbackCode == 14
        Return SE_Tok_MsgConShort
    ElseIf LastFeedbackCode == 15
        Return SE_Tok_MsgConAbandoned
    ElseIf LastFeedbackCode == 16
        Return SE_Tok_MsgConRefreshed
    ElseIf LastFeedbackCode == 17
        Return SE_Tok_MsgCycleAdv
    ElseIf LastFeedbackCode == 18
        Return SE_Tok_MsgRefreshed
    ElseIf LastFeedbackCode == 19
        Return SE_Tok_MsgConBusy
    ElseIf LastFeedbackCode == 20
        Return SE_Tok_MsgRiskToggled
    ElseIf LastFeedbackCode == 21
        Return SE_Tok_MsgCustomsFine
    ElseIf LastFeedbackCode == 22
        Return SE_Tok_MsgPirateCut
    ElseIf LastFeedbackCode == 23
        Return SE_Tok_MsgKioskDeployed
    ElseIf LastFeedbackCode == 24
        Return SE_Tok_MsgKioskPacked
    ElseIf LastFeedbackCode == 25
        Return SE_Tok_MsgBrokerToggled
    ElseIf LastFeedbackCode == 26
        Return SE_Tok_MsgRumorBought
    ElseIf LastFeedbackCode == 27
        Return SE_Tok_MsgRumorCool
    ElseIf LastFeedbackCode == 28
        Return SE_Tok_MsgOpClaimed
    ElseIf LastFeedbackCode == 29
        Return SE_Tok_MsgOpNotReady
    ElseIf LastFeedbackCode == 30
        Return SE_Tok_MsgRushLocked
    ElseIf LastFeedbackCode == 31
        Return SE_Tok_MsgRushAccepted
    ElseIf LastFeedbackCode == 32
        Return SE_Tok_MsgRushDelivered
    ElseIf LastFeedbackCode == 33
        Return SE_Tok_MsgRushAbandoned
    ElseIf LastFeedbackCode == 34
        Return SE_Tok_MsgRushRefreshed
    ElseIf LastFeedbackCode == 35
        Return SE_Tok_MsgRushBusy
    EndIf
    Return SE_Tok_MsgReady
EndFunction

Message Function GetPriceTag(Int aiGood, Int aiHub)
    Int news = GetNewsDeltaPct(aiGood, aiHub)
    If news >= 25
        Return SE_Tok_TagSurge
    EndIf
    Int bm = GetBaseMult(aiGood, aiHub)
    If bm <= 80 || news <= -20
        Return SE_Tok_TagCheap
    ElseIf bm >= 125
        Return SE_Tok_TagHigh
    EndIf
    Return SE_Tok_TagFair
EndFunction

Function PopulateDesktopTokens(ObjectReference t, Actor p)
    If t == None || p == None
        Return
    EndIf
    PopulateDesktopTokensFast(t, p, DetectCurrentHubIndex(p), Game.GetPlayerHomeSpaceShip())
EndFunction

Function PopulateDesktopTokensFast(ObjectReference t, Actor p, Int aiHub, SpaceshipReference akHome)
    If t == None || p == None
        Return
    EndIf
    If aiHub >= 0 && HubTokens != None && aiHub < HubTokens.Length
        SetTok(t, "CurHubTok", HubTokens[aiHub])
        SetTok(t, "DockTok", SE_Tok_DockReady)
    Else
        SetTok(t, "CurHubTok", SE_Tok_HubNone)
        SetTok(t, "DockTok", SE_Tok_DockRemote)
    EndIf

    Int credits = 0
    If Credits001 != None
        credits = p.GetItemCount(Credits001)
    EndIf
    Int shipUsed = 0
    Int shipMax = 0
    If akHome != None
        shipUsed = akHome.GetWeightInContainer() as Int
        shipMax = akHome.GetShipMaxCargoWeight() as Int
    EndIf
    Int shipFree = shipMax - shipUsed
    If shipFree < 0
        shipFree = 0
    EndIf

    t.AddTextReplacementValue("PlayCr", credits)
    t.AddTextReplacementValue("ShipUsed", shipUsed)
    t.AddTextReplacementValue("ShipMax", shipMax)
    t.AddTextReplacementValue("ShipFree", shipFree)
    t.AddTextReplacementValue("NetProfit", NetProfit)

    Int r = GetTraderRank()
    If RankTokens != None && r < RankTokens.Length
        SetTok(t, "RankTok", RankTokens[r])
    EndIf
    If NewsTitleTokens != None && NewsEvent < NewsTitleTokens.Length
        SetTok(t, "NewsTitleTok", NewsTitleTokens[NewsEvent])
    EndIf
    If NewsDescTokens != None && NewsEvent < NewsDescTokens.Length
        SetTok(t, "NewsDescTok", NewsDescTokens[NewsEvent])
    EndIf
EndFunction

Function PopulateAllTokensFast(ObjectReference t, Actor p, Int aiHub, SpaceshipReference akHome)
    PopulateDesktopTokensFast(t, p, aiHub, akHome)
    PopulateSubpageOnlyFast(t, p, aiHub, akHome)
EndFunction

Function PopulateSubpageTokens(ObjectReference t, Actor p)
    If t == None || p == None
        Return
    EndIf
    PopulateAllTokensFast(t, p, DetectCurrentHubIndex(p), Game.GetPlayerHomeSpaceShip())
EndFunction

Function PopulateSubpageOnlyFast(ObjectReference t, Actor p, Int aiHub, SpaceshipReference akHome)
    If t == None || p == None
        Return
    EndIf
    SetTok(t, "FeedbackTok", GetFeedbackMessage())
    If ThemeTokens != None && ThemeIndex < ThemeTokens.Length
        SetTok(t, "ThemeTok", ThemeTokens[ThemeIndex])
    EndIf
    If CachedFRSites > 0 && SE_Tok_CharterActive != None
        SetTok(t, "CharterTok", SE_Tok_CharterActive)
    ElseIf HasFrontierCharter() && SE_Tok_CharterNone != None
        SetTok(t, "CharterTok", SE_Tok_CharterNone)
    Else
        SetTok(t, "CharterTok", SE_Tok_CharterOff)
    EndIf
    t.AddTextReplacementValue("FRSitesCnt", CachedFRSites)
    t.AddTextReplacementValue("CharterPct", GetCharterSellBonusPct())

    If bEnableTradeRisk && SE_Tok_RiskOn != None
        SetTok(t, "RiskTok", SE_Tok_RiskOn)
    ElseIf SE_Tok_RiskOff != None
        SetTok(t, "RiskTok", SE_Tok_RiskOff)
    EndIf

    If HasFRRoleBit(1)
        SetTok(t, "SynMining", SE_Tok_Yes)
    Else
        SetTok(t, "SynMining", SE_Tok_RoleSynNone)
    EndIf
    If HasFRRoleBit(2)
        SetTok(t, "SynTrade", SE_Tok_Yes)
    Else
        SetTok(t, "SynTrade", SE_Tok_RoleSynNone)
    EndIf
    If HasFRRoleBit(4)
        SetTok(t, "SynRes", SE_Tok_Yes)
    Else
        SetTok(t, "SynRes", SE_Tok_RoleSynNone)
    EndIf
    If HasFRRoleBit(8)
        SetTok(t, "SynFarm", SE_Tok_Yes)
    Else
        SetTok(t, "SynFarm", SE_Tok_RoleSynNone)
    EndIf

    t.AddTextReplacementValue("TotalRev", TotalRevenue)
    t.AddTextReplacementValue("TotalTrades", TotalTrades)
    t.AddTextReplacementValue("ConDone", ContractsDone)

    Int refHub = aiHub
    If refHub < 0
        refHub = 0
    EndIf

    Int fee = GetBrokerFeePct()
    Int charterBonus = GetCharterSellBonusPct()
    Int guildBonus = GetGuildMasterBonusPct()

    Int g = 0
    While g < 20
        Int mid = GetMidPrice(g, refHub)
        Int roleBonus = GetRoleMarginBonusPct(g)
        Int bMult = 100 + fee - roleBonus
        If bMult < 50
            bMult = 50
        EndIf
        Int bp = (mid * bMult) / 100
        If bp < 5
            bp = 5
        EndIf
        Int sp = (mid * (100 - fee + charterBonus + roleBonus + guildBonus)) / 100
        If sp < 4
            sp = 4
        EndIf
        t.AddTextReplacementValue("G" + g + "Buy", bp)
        t.AddTextReplacementValue("G" + g + "Sell", sp)
        t.AddTextReplacementValue("G" + g + "Stk", GetStock(g, refHub))
        t.AddTextReplacementValue("G" + g + "Own", GetOwnedCountFast(g, p, akHome))
        SetTok(t, "G" + g + "Tag", GetPriceTag(g, refHub))
        g += 1
    EndWhile

    PopulateOrderDeskTokens(t, p, refHub)
    PopulateBestRoutes(t, akHome)
    PopulateHubSheet(t, ViewHubIndex)
    PopulateContractTokens(t)
    PopulateBrokerTokens(t)
EndFunction

Function PopulateOrderDeskTokens(ObjectReference t, Actor p, Int aiHub)
    If GoodTokens != None && SelectedGood < GoodTokens.Length
        SetTok(t, "SelGoodTok", GoodTokens[SelectedGood])
    EndIf
    t.AddTextReplacementValue("SelWt", UnitWeights[SelectedGood] as Int)
    Int bp = GetBuyPrice(SelectedGood, aiHub)
    Int sp = GetSellPrice(SelectedGood, aiHub)
    t.AddTextReplacementValue("SelBuy", bp)
    t.AddTextReplacementValue("SelSell", sp)
    t.AddTextReplacementValue("SelStk", GetStock(SelectedGood, aiHub))
    t.AddTextReplacementValue("SelOwn", GetOwnedCount(SelectedGood, p))
    t.AddTextReplacementValue("SelAvgCost", AvgCost[SelectedGood])
    t.AddTextReplacementValue("SelUnitProf", sp - AvgCost[SelectedGood])
    SetTok(t, "SelTagTok", GetPriceTag(SelectedGood, aiHub))
EndFunction

Function PopulateBestRoutes(ObjectReference t, SpaceshipReference akHome = None)
    If LastRoutesVersion == MarketStateVersion
        Return
    EndIf

    Int fee = GetBrokerFeePct()
    Int charterBonus = GetCharterSellBonusPct()
    Int guildBonus = GetGuildMasterBonusPct()

    Int shipCap = 450
    SpaceshipReference home = akHome
    If home == None
        home = Game.GetPlayerHomeSpaceShip()
    EndIf
    If home != None
        shipCap = home.GetShipMaxCargoWeight() as Int
    EndIf
    If shipCap < 100
        shipCap = 100
    EndIf

    Int[] topProfKg = new Int[5]
    Int[] topProf = new Int[5]
    Int[] topTripProf = new Int[5]
    Int[] topGood = new Int[5]
    Int[] topBuyH = new Int[5]
    Int[] topSellH = new Int[5]
    Int[] topBuyP = new Int[5]
    Int[] topSellP = new Int[5]

    Int g = 0
    While g < 20
        Int roleBonus = GetRoleMarginBonusPct(g)
        Int bMult = 100 + fee - roleBonus
        If bMult < 50
            bMult = 50
        EndIf
        Int bestBH = 0
        Int bestBP = 999999
        Int bestSH = 0
        Int bestSP = 0
        Int h = 0
        While h < 8
            Int mid = GetMidPrice(g, h)
            Int bp = (mid * bMult) / 100
            If bp < 5
                bp = 5
            EndIf
            Int sp = (mid * (100 - fee + charterBonus + roleBonus + guildBonus)) / 100
            If sp < 4
                sp = 4
            EndIf
            If bp < bestBP && GetStock(g, h) > 0
                bestBP = bp
                bestBH = h
            EndIf
            If sp > bestSP
                bestSP = sp
                bestSH = h
            EndIf
            h += 1
        EndWhile

        Int prof = bestSP - bestBP
        If prof > 0 && bestBH != bestSH
            Float wt = UnitWeights[g]
            If wt < 0.1
                wt = 0.1
            EndIf
            Int profKg = ((prof as Float) / wt) as Int
            Int maxHold = ((shipCap as Float) / wt) as Int
            Int bStk = GetStock(g, bestBH)
            If maxHold > bStk
                maxHold = bStk
            EndIf
            If maxHold < 1
                maxHold = 1
            EndIf
            Int tripProf = maxHold * prof

            Int slot = 0
            While slot < 5
                If profKg > topProfKg[slot] || (profKg == topProfKg[slot] && prof > topProf[slot])
                    Int sh = 4
                    While sh > slot
                        topProfKg[sh] = topProfKg[sh - 1]
                        topProf[sh] = topProf[sh - 1]
                        topTripProf[sh] = topTripProf[sh - 1]
                        topGood[sh] = topGood[sh - 1]
                        topBuyH[sh] = topBuyH[sh - 1]
                        topSellH[sh] = topSellH[sh - 1]
                        topBuyP[sh] = topBuyP[sh - 1]
                        topSellP[sh] = topSellP[sh - 1]
                        sh -= 1
                    EndWhile
                    topProfKg[slot] = profKg
                    topProf[slot] = prof
                    topTripProf[slot] = tripProf
                    topGood[slot] = g
                    topBuyH[slot] = bestBH
                    topSellH[slot] = bestSH
                    topBuyP[slot] = bestBP
                    topSellP[slot] = bestSP
                    slot = 5
                Else
                    slot += 1
                EndIf
            EndWhile
        EndIf
        g += 1
    EndWhile

    If LastTopRouteGood == None || LastTopRouteGood.Length != 5
        LastTopRouteGood = new Int[5]
    EndIf
    Int r = 0
    While r < 5
        If topProf[r] > 0
            LastTopRouteGood[r] = topGood[r]
            SetTok(t, "R" + r + "Good", GoodTokens[topGood[r]])
            SetTok(t, "R" + r + "BuyHub", HubTokens[topBuyH[r]])
            SetTok(t, "R" + r + "SellHub", HubTokens[topSellH[r]])
            t.AddTextReplacementValue("R" + r + "BuyPr", topBuyP[r])
            t.AddTextReplacementValue("R" + r + "SellPr", topSellP[r])
            t.AddTextReplacementValue("R" + r + "Prof", topProf[r])
            t.AddTextReplacementValue("R" + r + "ProfKg", topProfKg[r])
            t.AddTextReplacementValue("R" + r + "TripProf", topTripProf[r])
        Else
            SetTok(t, "R" + r + "Good", SE_Tok_None)
            SetTok(t, "R" + r + "BuyHub", SE_Tok_None)
            SetTok(t, "R" + r + "SellHub", SE_Tok_None)
            t.AddTextReplacementValue("R" + r + "BuyPr", 0)
            t.AddTextReplacementValue("R" + r + "SellPr", 0)
            t.AddTextReplacementValue("R" + r + "Prof", 0)
            t.AddTextReplacementValue("R" + r + "ProfKg", 0)
            t.AddTextReplacementValue("R" + r + "TripProf", 0)
        EndIf
        r += 1
    EndWhile
    LastRoutesVersion = MarketStateVersion
EndFunction

Function PopulateHubSheet(ObjectReference t, Int aiHub)
    If LastHubSheetVersion == MarketStateVersion && LastHubSheetIdx == aiHub
        Return
    EndIf
    If HubTokens != None && aiHub >= 0 && aiHub < HubTokens.Length
        SetTok(t, "ViewHubTok", HubTokens[aiHub])
    EndIf
    Int fee = GetBrokerFeePct()
    Int charterBonus = GetCharterSellBonusPct()
    Int guildBonus = GetGuildMasterBonusPct()
    Int g = 0
    While g < 20
        Int mid = GetMidPrice(g, aiHub)
        Int roleBonus = GetRoleMarginBonusPct(g)
        Int bMult = 100 + fee - roleBonus
        If bMult < 50
            bMult = 50
        EndIf
        Int bp = (mid * bMult) / 100
        If bp < 5
            bp = 5
        EndIf
        Int sp = (mid * (100 - fee + charterBonus + roleBonus + guildBonus)) / 100
        If sp < 4
            sp = 4
        EndIf
        t.AddTextReplacementValue("H" + g + "Buy", bp)
        t.AddTextReplacementValue("H" + g + "Sell", sp)
        t.AddTextReplacementValue("H" + g + "Stk", GetStock(g, aiHub))
        g += 1
    EndWhile
    LastHubSheetVersion = MarketStateVersion
    LastHubSheetIdx = aiHub
EndFunction

Function PopulateContractTokens(ObjectReference t)
    If ActiveConGood >= 0
        SetTok(t, "ActConStateTok", SE_Tok_MsgConActive)
        SetTok(t, "ActConGood", GoodTokens[ActiveConGood])
        SetTok(t, "ActConDest", HubTokens[ActiveConDest])
        t.AddTextReplacementValue("ActConQty", ActiveConQty)
        t.AddTextReplacementValue("ActConBonus", ActiveConBonus)
        t.AddTextReplacementValue("ActConHours", ActiveConHours)
    Else
        SetTok(t, "ActConStateTok", SE_Tok_NoContract)
        SetTok(t, "ActConGood", SE_Tok_None)
        SetTok(t, "ActConDest", SE_Tok_None)
        t.AddTextReplacementValue("ActConQty", 0)
        t.AddTextReplacementValue("ActConBonus", 0)
        t.AddTextReplacementValue("ActConHours", 0)
    EndIf

    Int i = 0
    While i < 3
        SetTok(t, "C" + i + "Good", GoodTokens[ConGood[i]])
        SetTok(t, "C" + i + "Dest", HubTokens[ConDest[i]])
        t.AddTextReplacementValue("C" + i + "Qty", ConQty[i])
        t.AddTextReplacementValue("C" + i + "Bonus", ConBonus[i])
        i += 1
    EndWhile
EndFunction

Event ObjectReference.OnTerminalMenuItemRun(ObjectReference akSender, int auiMenuItemID, TerminalMenu akTerminalBase, ObjectReference akTerminalRef)
    Bool isSlate = (akSender == HiddenTerminalRef || akTerminalRef == HiddenTerminalRef)
    Bool isBroker = (akSender == HiddenBrokerRef || akTerminalRef == HiddenBrokerRef)
    If !isSlate && !isBroker
        Return
    EndIf
    ObjectReference tRef = akTerminalRef
    If tRef == None
        If isBroker
            tRef = HiddenBrokerRef
        Else
            tRef = HiddenTerminalRef
        EndIf
    EndIf
    Actor p = Game.GetPlayer()
    If tRef == None || p == None
        Return
    EndIf

    If isBroker
        bTokensPrimed = false
    Else
        bBrokerTokensPrimed = false
    EndIf

    If auiMenuItemID != 104 && bPendingCatalogOpen
        bPendingCatalogOpen = false
        PendingCatalogTicks = 0
    EndIf

    If auiMenuItemID == 103
        QuickSellAllCrates(p)
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 104
        bPendingCatalogOpen = true
        PendingCatalogTicks = 0
        StartTimer(0.15, 2)
        Debug.Notification("3D Visual Commodity Catalog armed - press TAB to close terminal and open 3D Viewer!")
    ElseIf auiMenuItemID >= 200 && auiMenuItemID <= 219
        SelectedGood = auiMenuItemID - 200
        LastFeedbackCode = 0
        Int refHub = DetectCurrentHubIndex(p)
        If refHub < 0
            refHub = 0
        EndIf
        PopulateOrderDeskTokens(tRef, p, refHub)
        SetTok(tRef, "FeedbackTok", GetFeedbackMessage())
    ElseIf auiMenuItemID == 301
        BuyCommodity(SelectedGood, 1, p)
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 302
        BuyCommodity(SelectedGood, 5, p)
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 303
        BuyCommodity(SelectedGood, 10, p)
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 304
        BuyCommodity(SelectedGood, 0, p)
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 311
        SellCommodity(SelectedGood, 1, p)
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 312
        SellCommodity(SelectedGood, 5, p)
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 313
        SellCommodity(SelectedGood, 0, p)
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 401
        MarketStateVersion += 1
        RefreshFrontierSynergy()
        LastFeedbackCode = 18
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID >= 410 && auiMenuItemID <= 417
        ViewHubIndex = auiMenuItemID - 410
        PopulateHubSheet(tRef, ViewHubIndex)
    ElseIf auiMenuItemID >= 420 && auiMenuItemID <= 424
        Int rSlot = auiMenuItemID - 420
        If LastTopRouteGood != None && rSlot < LastTopRouteGood.Length
            SelectedGood = LastTopRouteGood[rSlot]
            LastFeedbackCode = 0
            Int refHubR = DetectCurrentHubIndex(p)
            If refHubR < 0
                refHubR = 0
            EndIf
            PopulateOrderDeskTokens(tRef, p, refHubR)
            SetTok(tRef, "FeedbackTok", GetFeedbackMessage())
        EndIf
    ElseIf auiMenuItemID == 501
        DeliverActiveContract(p)
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID >= 502 && auiMenuItemID <= 504
        AcceptContract(auiMenuItemID - 502)
        PopulateContractTokens(tRef)
        SetTok(tRef, "FeedbackTok", GetFeedbackMessage())
    ElseIf auiMenuItemID == 505
        RollContracts()
        LastFeedbackCode = 16
        PopulateContractTokens(tRef)
        SetTok(tRef, "FeedbackTok", GetFeedbackMessage())
    ElseIf auiMenuItemID == 506
        ActiveConGood = -1
        ActiveConHours = 0
        LastFeedbackCode = 15
        PopulateContractTokens(tRef)
        SetTok(tRef, "FeedbackTok", GetFeedbackMessage())
    ElseIf auiMenuItemID >= 901 && auiMenuItemID <= 907
        ThemeIndex = auiMenuItemID - 901
        If ThemeTokens != None && ThemeIndex < ThemeTokens.Length
            SetTok(tRef, "ThemeTok", ThemeTokens[ThemeIndex])
        EndIf
        Debug.Notification("Exchange OS Theme updated! Reopen slate to view the new theme.")
    ElseIf auiMenuItemID == 910
        AdvanceMarketCycle()
        LastFeedbackCode = 17
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 915
        bEnableTradeRisk = !bEnableTradeRisk
        LastFeedbackCode = 20
        If bEnableTradeRisk
            SetTok(tRef, "RiskTok", SE_Tok_RiskOn)
            Debug.Notification("Black-Market & Pirate Risk: ON.")
        Else
            SetTok(tRef, "RiskTok", SE_Tok_RiskOff)
            Debug.Notification("Black-Market & Pirate Risk: OFF (Safe Trade Mode).")
        EndIf
        SetTok(tRef, "FeedbackTok", GetFeedbackMessage())
    ElseIf auiMenuItemID == 920
        bUseClassicPopup = true
        Debug.Notification("Switched to Classic MessageBox Mode. Reopen the slate anytime.")
    ElseIf auiMenuItemID == 710
        BuyMarketRumorLead(p)
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 711
        DeployKioskAndBroker(p)
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 712
        PackUpKioskAndBroker(true)
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 713
        ToggleBrokerNPC(p)
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 714
        RotateKiosk90()
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 721
        If TryAdvanceGuildOp(p)
            LastFeedbackCode = 28
        Else
            LastFeedbackCode = 29
        EndIf
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 722
        RefreshFrontierSynergy()
        SyncGuildObjectives()
        LastFeedbackCode = 18
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 731
        DeliverRushContract(p)
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 732 || auiMenuItemID == 733
        AcceptRushContract(auiMenuItemID - 732)
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 734
        If GuildStage < 3
            LastFeedbackCode = 30
        Else
            RollRushContracts()
            LastFeedbackCode = 34
        EndIf
        PopulateSubpageTokens(tRef, p)
    ElseIf auiMenuItemID == 735
        If RushConGood >= 0
            RushConGood = -1
            RushConHours = 0
            SetObjectiveDisplayed(60, false)
            LastFeedbackCode = 33
        EndIf
        PopulateSubpageTokens(tRef, p)
    EndIf
EndEvent

Function OpenClassicMenu(Actor akPlayer)
    If akPlayer == None || SE_Msg_ClassicMenu == None
        Return
    EndIf
    While true
        Int c = SE_Msg_ClassicMenu.Show()
        If c == 0
            Int h = DetectCurrentHubIndex(akPlayer)
            If h < 0
                Debug.MessageBox("Galactic Exchange\n\nYou are currently in deep space. Fly into Alpha Centauri, Sol, Cheyenne, Volii, Valo, Porrima, Kryx, or Narion to trade.\n\nNet Profit: " + NetProfit + " cr")
            Else
                Debug.MessageBox("Galactic Exchange\n\nDocked in Hub #" + (h + 1) + ".\nNet Profit: " + NetProfit + " cr\nTrades: " + TotalTrades + "\nContracts Done: " + ContractsDone)
            EndIf
        ElseIf c == 1
            Debug.MessageBox("Galactic Exchange News Event #" + NewsEvent + "\n\nSwitch back to Terminal OS Mode for full Top 5 live Best Routes and prices!")
        ElseIf c == 2
            If ActiveConGood >= 0
                Debug.MessageBox("Active Haul Contract\n\nQuantity: " + ActiveConQty + "\nBonus: +" + ActiveConBonus + " cr\nTime Left: " + ActiveConHours + "h in-game")
            Else
                Debug.MessageBox("No active Haul Contract.")
            EndIf
        ElseIf c == 3
            bUseClassicPopup = false
            Debug.Notification("Switched back to Terminal OS Mode! Reopen Galactic Exchange Slate.")
            Return
        Else
            Return
        EndIf
    EndWhile
EndFunction

; ============================================================================
; v1.4 Trade Guild Broker, Physical Kiosk, 5-Step Ops & High-Stakes Rush
; ============================================================================

Function EnsureV14Initialized()
    If RushOfferGood == None || RushOfferGood.Length != 2
        RushOfferGood = new Int[2]
        RushOfferDest = new Int[2]
        RushOfferQty = new Int[2]
        RushOfferBonus = new Int[2]
        RollRushContracts()
    EndIf
    If RushRewardIdx < 12 || RushRewardIdx > 19
        RushRewardIdx = 14
        RushRewardQty = 12
    EndIf
EndFunction

Int Function GetGuildMasterBonusPct()
    If GuildStage >= 5
        Return 3
    EndIf
    Return 0
EndFunction

Form Function GetBrokerTerminalForm(Int aiTheme)
    If aiTheme == 1 && SE_Term_Broker_UC != None
        Return SE_Term_Broker_UC
    ElseIf aiTheme == 2 && SE_Term_Broker_Ryujin != None
        Return SE_Term_Broker_Ryujin
    ElseIf aiTheme == 3 && SE_Term_Broker_Freestar != None
        Return SE_Term_Broker_Freestar
    ElseIf aiTheme == 4 && SE_Term_Broker_NASA != None
        Return SE_Term_Broker_NASA
    ElseIf aiTheme == 5 && SE_Term_Broker_CrimsonFleet != None
        Return SE_Term_Broker_CrimsonFleet
    ElseIf aiTheme == 6 && SE_Term_Broker_Slayton != None
        Return SE_Term_Broker_Slayton
    EndIf
    Return SE_Term_Broker_Constellation
EndFunction

Function OpenBrokerOS(Actor akPlayer)
    EnsureInitialized()
    EnsureV14Initialized()
    If akPlayer == None
        Return
    EndIf
    Form termForm = GetBrokerTerminalForm(ThemeIndex)
    If termForm == None
        OpenTerminalOS(akPlayer)
        Return
    EndIf

    If HiddenBrokerRef != None && HiddenBrokerTheme != ThemeIndex
        UnregisterForRemoteEvent(HiddenBrokerRef, "OnTerminalMenuItemRun")
        HiddenBrokerRef.DisableNoWait(false)
        HiddenBrokerRef.Delete()
        HiddenBrokerRef = None
        bBrokerTokensPrimed = false
        LastRoutesVersion = 0
        LastHubSheetVersion = 0
        LastHubSheetIdx = -1
    EndIf

    Bool needsWarmup = false
    If HiddenBrokerRef == None
        HiddenBrokerRef = akPlayer.PlaceAtMe(termForm, 1, true, false, false)
        HiddenBrokerTheme = ThemeIndex
        needsWarmup = true
        If HiddenBrokerRef != None
            RegisterForRemoteEvent(HiddenBrokerRef, "OnTerminalMenuItemRun")
        EndIf
    EndIf

    If HiddenBrokerRef == None
        OpenTerminalOS(akPlayer)
        Return
    EndIf

    If needsWarmup || HiddenBrokerRef.IsDisabled() || !HiddenBrokerRef.Is3DLoaded() || HiddenBrokerRef.GetParentCell() != akPlayer.GetParentCell() || HiddenBrokerRef.GetDistance(akPlayer) > 150.0
        HiddenBrokerRef.MoveTo(akPlayer, 0.0, 0.0, -0.4, false)
        HiddenBrokerRef.SetScale(0.001)
        HiddenBrokerRef.EnableNoWait(false)
        If !HiddenBrokerRef.Is3DLoaded()
            HiddenBrokerRef.WaitFor3DLoad()
        EndIf
    EndIf

    Int hub = DetectCurrentHubIndex(akPlayer)
    SpaceshipReference home = Game.GetPlayerHomeSpaceShip()
    LastFeedbackCode = 0

    PopulateDesktopTokensFast(HiddenBrokerRef, akPlayer, hub, home)
    SetTok(HiddenBrokerRef, "FeedbackTok", GetFeedbackMessage())
    PopulateBrokerTokens(HiddenBrokerRef)
    Bool ok = HiddenBrokerRef.Activate(akPlayer, true)
    If ok
        RefreshFrontierSynergy()
        PopulateSubpageOnlyFast(HiddenBrokerRef, akPlayer, hub, home)
        bBrokerTokensPrimed = true
    EndIf

    If !ok
        Debug.Notification("Broker Terminal blocked here - opening Exchange Slate view.")
        OpenTerminalOS(akPlayer)
    EndIf
EndFunction

Function DeployKioskAndBroker(Actor akPlayer)
    If akPlayer == None || SE_PhysicalKiosk == None
        Return
    EndIf
    PackUpKioskAndBroker(false)

    Float ang = akPlayer.GetAngleZ()
    Float offX = 1.6 * Math.Sin(ang)
    Float offY = 1.6 * Math.Cos(ang)

    DeployedKioskRef = akPlayer.PlaceAtMe(SE_PhysicalKiosk, 1, true, false, false)
    If DeployedKioskRef != None
        DeployedKioskRef.MoveTo(akPlayer, offX, offY, 0.0, false)
        DeployedKioskRef.SetAngle(0.0, 0.0, ang)
        DeployedKioskRef.EnableNoWait(false)
    EndIf

    If bBrokerEnabled && SE_NPC_Broker != None && DeployedKioskRef != None
        SpawnBrokerNearKiosk(ang)
    EndIf

    LastFeedbackCode = 23
    Debug.Notification("Exchange Kiosk deployed! Activate the kiosk or Maren Vance anytime.")
EndFunction

Function RotateKiosk90()
    If DeployedKioskRef == None
        Debug.Notification("Deploy the Physical Exchange Kiosk first before rotating it.")
        Return
    EndIf
    Float curZ = DeployedKioskRef.GetAngleZ()
    DeployedKioskRef.SetAngle(0.0, 0.0, curZ + 90.0)
    LastFeedbackCode = 23
    Debug.Notification("Rotated Physical Exchange Kiosk 90 degrees.")
EndFunction

Function SpawnBrokerNearKiosk(Float afBaseAngle)
    If DeployedKioskRef == None || SE_NPC_Broker == None
        Return
    EndIf
    If DeployedBrokerRef != None
        UnregisterForRemoteEvent(DeployedBrokerRef, "OnActivate")
        If SE_Alias_Broker != None
            SE_Alias_Broker.RemoveRef(DeployedBrokerRef)
        EndIf
        DeployedBrokerRef.DisableNoWait(false)
        DeployedBrokerRef.Delete()
        DeployedBrokerRef = None
    EndIf

    Float bAng = afBaseAngle + 55.0
    Float bOffX = 1.4 * Math.Sin(bAng)
    Float bOffY = 1.4 * Math.Cos(bAng)

    DeployedBrokerRef = DeployedKioskRef.PlaceAtMe(SE_NPC_Broker, 1, true, false, false)
    If DeployedBrokerRef != None
        DeployedBrokerRef.MoveTo(DeployedKioskRef, bOffX, bOffY, 0.0, false)
        DeployedBrokerRef.SetAngle(0.0, 0.0, afBaseAngle + 180.0)
        DeployedBrokerRef.BlockActivation(true, false)
        If SE_LinkKioskHome != None
            DeployedBrokerRef.SetLinkedRef(DeployedKioskRef, SE_LinkKioskHome)
        EndIf
        If SE_Alias_Broker != None
            SE_Alias_Broker.AddRef(DeployedBrokerRef)
        EndIf
        Actor bAct = DeployedBrokerRef as Actor
        If bAct != None
            bAct.SetEssential(true)
            If SE_BrokerFaction != None
                bAct.AddToFaction(SE_BrokerFaction)
            EndIf
            bAct.EvaluatePackage()
        EndIf
        RegisterForRemoteEvent(DeployedBrokerRef, "OnActivate")
    EndIf
EndFunction

Function PackUpKioskAndBroker(Bool abNotify)
    If DeployedBrokerRef != None
        UnregisterForRemoteEvent(DeployedBrokerRef, "OnActivate")
        If SE_Alias_Broker != None
            SE_Alias_Broker.RemoveRef(DeployedBrokerRef)
        EndIf
        DeployedBrokerRef.DisableNoWait(false)
        DeployedBrokerRef.Delete()
        DeployedBrokerRef = None
    EndIf
    If DeployedKioskRef != None
        DeployedKioskRef.DisableNoWait(false)
        DeployedKioskRef.Delete()
        DeployedKioskRef = None
    EndIf
    If abNotify
        LastFeedbackCode = 24
        Debug.Notification("Physical Exchange Kiosk & Maren Vance packed up.")
    EndIf
EndFunction

Function ToggleBrokerNPC(Actor akPlayer)
    bBrokerEnabled = !bBrokerEnabled
    If DeployedKioskRef != None
        If bBrokerEnabled
            Float ang = 0.0
            If akPlayer != None
                ang = akPlayer.GetAngleZ()
            Else
                ang = DeployedKioskRef.GetAngleZ() + 180.0
            EndIf
            SpawnBrokerNearKiosk(ang)
            Debug.Notification("Broker NPC: Maren Vance ON (stationed at your Kiosk).")
        ElseIf DeployedBrokerRef != None
            UnregisterForRemoteEvent(DeployedBrokerRef, "OnActivate")
            If SE_Alias_Broker != None
                SE_Alias_Broker.RemoveRef(DeployedBrokerRef)
            EndIf
            DeployedBrokerRef.DisableNoWait(false)
            DeployedBrokerRef.Delete()
            DeployedBrokerRef = None
            Debug.Notification("Broker NPC: OFF (Kiosk-only mode).")
        EndIf
    Else
        If bBrokerEnabled
            Debug.Notification("Broker NPC: ON (Maren will spawn when you deploy the Kiosk).")
        Else
            Debug.Notification("Broker NPC: OFF (Kiosk-only mode on next deploy).")
        EndIf
    EndIf
    LastFeedbackCode = 25
EndFunction

Event ObjectReference.OnActivate(ObjectReference akSender, ObjectReference akActionRef)
    Actor p = Game.GetPlayer()
    If akSender == DeployedBrokerRef && akActionRef == p
        OpenBrokerOS(p)
    EndIf
EndEvent

Function SyncGuildObjectives()
    Int i = 0
    While i < 5
        Int objId = (i + 1) * 10
        If i < GuildStage
            SetObjectiveCompleted(objId, true)
        ElseIf i == GuildStage
            SetObjectiveDisplayed(objId, true)
        Else
            SetObjectiveDisplayed(objId, false)
        EndIf
        i += 1
    EndWhile
    If RushConGood >= 0
        SetObjectiveDisplayed(60, true)
    Else
        SetObjectiveDisplayed(60, false)
    EndIf
EndFunction

Bool Function IsCurrentOpReady()
    If GuildStage == 0
        Return OpProfitTrades >= 2
    ElseIf GuildStage == 1
        Return OpReliefDelivered >= 4
    ElseIf GuildStage == 2
        Return ContractsDone >= 2
    ElseIf GuildStage == 3
        Return OpShadowDelivered >= 2
    ElseIf GuildStage == 4
        Return NetProfit >= 100000 || (CachedFRSites >= 2 && NetProfit >= 50000)
    EndIf
    Return false
EndFunction

Bool Function TryAdvanceGuildOp(Actor akPlayer)
    If akPlayer == None || GuildStage >= 5
        Return false
    EndIf
    If !IsCurrentOpReady()
        Return false
    EndIf

    Int doneIdx = GuildStage
    Int doneObj = (doneIdx + 1) * 10
    Int reward = 1500
    String perkNote = "Insider Tips unlocked!"
    If doneIdx == 1
        reward = 3500
        perkNote = "VIP Broker Fee Cut (-1% fee permanently)!"
    ElseIf doneIdx == 2
        reward = 6000
        perkNote = "High-Stakes Rush Contracts unlocked!"
    ElseIf doneIdx == 3
        reward = 10000
        perkNote = "Smuggler's Bypass (35% -> 17% customs risk)!"
    ElseIf doneIdx == 4
        reward = 20000
        perkNote = "Guild Master Dividend (+3% sell & contract bonus)!"
    EndIf

    If Credits001 != None
        akPlayer.AddItem(Credits001, reward, false)
    EndIf
    SetObjectiveCompleted(doneObj, true)
    GuildStage += 1
    If GuildStage < 5
        SetObjectiveDisplayed((GuildStage + 1) * 10, true)
    EndIf
    MarketStateVersion += 1
    SyncExchangeGlobals()
    Debug.Notification("Trade Guild Op " + GuildStage + " complete! +" + reward + " cr | " + perkNote)
    Return true
EndFunction

Function AutoCheckGuildOps(Actor akPlayer)
    Int iterGuard = 0
    While iterGuard < 5 && GuildStage < 5 && TryAdvanceGuildOp(akPlayer)
        iterGuard += 1
    EndWhile
EndFunction

Bool Function IsRumorReady()
    Float now = Utility.GetCurrentGameTime()
    Return (now - LastRumorGameTime) >= 0.5
EndFunction

Function BuyMarketRumorLead(Actor akPlayer)
    If akPlayer == None || Credits001 == None
        Return
    EndIf
    If !IsRumorReady()
        LastFeedbackCode = 27
        Debug.Notification("Maren needs 12h in-game to verify fresh market intel.")
        Return
    EndIf
    If akPlayer.GetItemCount(Credits001) < 500
        LastFeedbackCode = 3
        Debug.Notification("Need 500 cr for a Market Rumor Lead.")
        Return
    EndIf

    akPlayer.RemoveItem(Credits001, 500, false)
    Int nextNews = Utility.RandomInt(1, 8)
    If nextNews == NewsEvent
        nextNews = (nextNews % 8) + 1
    EndIf
    NewsEvent = nextNews
    LastRumorGameTime = Utility.GetCurrentGameTime()
    MarketStateVersion += 1
    LastFeedbackCode = 26
    Debug.Notification("Market Rumor acquired! New +40% Galactic News surge live in Best Routes.")
EndFunction

Function RollRushContracts()
    If RushOfferGood == None || RushOfferGood.Length != 2
        RushOfferGood = new Int[2]
        RushOfferDest = new Int[2]
        RushOfferQty = new Int[2]
        RushOfferBonus = new Int[2]
    EndIf
    Int i = 0
    While i < 2
        Int g = Utility.RandomInt(0, 11)
        Int dest = Utility.RandomInt(0, 7)
        Int qty = Utility.RandomInt(4, 9)
        Int baseB = (qty * BasePrices[g]) / 3
        If baseB < 1200
            baseB = 1200
        EndIf
        RushOfferGood[i] = g
        RushOfferDest[i] = dest
        RushOfferQty[i] = qty
        RushOfferBonus[i] = baseB * 2
        i += 1
    EndWhile
EndFunction

Function AcceptRushContract(Int aiIdx)
    If GuildStage < 3
        LastFeedbackCode = 30
        Debug.Notification("Complete Trade Guild Op 3 to unlock High-Stakes Rush Contracts.")
        Return
    EndIf
    If RushConGood >= 0
        LastFeedbackCode = 35
        Return
    EndIf
    If aiIdx < 0 || aiIdx > 1
        Return
    EndIf
    EnsureV14Initialized()
    RushConGood = RushOfferGood[aiIdx]
    RushConDest = RushOfferDest[aiIdx]
    RushConQty = RushOfferQty[aiIdx]
    RushConBonus = RushOfferBonus[aiIdx]
    RushConHours = 48
    Int rollR = Utility.RandomInt(0, 2)
    If rollR == 0
        RushRewardIdx = 14 ; Titanium
        RushRewardQty = 15
    ElseIf rollR == 1
        RushRewardIdx = 17 ; Zero Wire
        RushRewardQty = 10
    Else
        RushRewardIdx = 19 ; Vytinium Fuel Rod
        RushRewardQty = 2
    EndIf
    SetObjectiveDisplayed(60, true)
    LastFeedbackCode = 31
    Debug.Notification("High-Stakes Rush accepted! Deliver within 48h for 2x bonus + rare crate.")
EndFunction

Function DeliverRushContract(Actor akPlayer)
    If akPlayer == None
        Return
    EndIf
    If GuildStage < 3
        LastFeedbackCode = 30
        Return
    EndIf
    If RushConGood < 0
        LastFeedbackCode = 14
        Return
    EndIf
    Int hub = DetectCurrentHubIndex(akPlayer)
    If hub != RushConDest
        LastFeedbackCode = 13
        Debug.Notification("Fly to the High-Stakes Rush destination system to deliver.")
        Return
    EndIf
    Int own = GetOwnedCount(RushConGood, akPlayer)
    If own < RushConQty
        LastFeedbackCode = 14
        Debug.Notification("Missing required Rush cargo (" + own + " / " + RushConQty + ").")
        Return
    EndIf

    Form f = CommodityForms[RushConGood]
    SpaceshipReference home = Game.GetPlayerHomeSpaceShip()
    Int shipOwn = 0
    If home != None && f != None
        shipOwn = home.GetItemCount(f)
    EndIf
    Int fromShip = RushConQty
    If fromShip > shipOwn
        fromShip = shipOwn
    EndIf
    Int fromInv = RushConQty - fromShip
    If fromShip > 0 && home != None
        home.RemoveItem(f, fromShip, false)
    EndIf
    If fromInv > 0
        akPlayer.RemoveItem(f, fromInv, false)
    EndIf

    Int saleVal = RushConQty * GetSellPrice(RushConGood, hub)
    Int bonusPay = RushConBonus
    If GuildStage >= 5
        bonusPay = (bonusPay * 103) / 100
    EndIf
    Int totalPay = saleVal + bonusPay
    akPlayer.AddItem(Credits001, totalPay, false)

    If CommodityForms != None && RushRewardIdx < CommodityForms.Length && CommodityForms[RushRewardIdx] != None
        If home != None
            home.AddItem(CommodityForms[RushRewardIdx], RushRewardQty, false)
        Else
            akPlayer.AddItem(CommodityForms[RushRewardIdx], RushRewardQty, false)
        EndIf
    EndIf

    NetProfit += bonusPay + (saleVal - (RushConQty * AvgCost[RushConGood]))
    TotalRevenue += totalPay
    ContractsDone += 1
    MarketStateVersion += 1
    RushConGood = -1
    RushConHours = 0
    SetObjectiveDisplayed(60, false)
    LastFeedbackCode = 32
    Debug.Notification("High-Stakes Rush delivered! +" + totalPay + " cr & +" + RushRewardQty + " rare resource reward!")
    AutoCheckGuildOps(akPlayer)
    SyncExchangeGlobals()
EndFunction

Function PopulateBrokerTokens(ObjectReference t)
    If t == None
        Return
    EndIf
    EnsureV14Initialized()

    t.AddTextReplacementValue("GuildStage", GuildStage)
    t.AddTextReplacementValue("Op1Cnt", OpProfitTrades)
    t.AddTextReplacementValue("Op2Cnt", OpReliefDelivered)
    t.AddTextReplacementValue("Op4Cnt", OpShadowDelivered)

    If GuildStage == 0
        SetTok(t, "CurOpTitleTok", SE_Tok_Op1)
    ElseIf GuildStage == 1
        SetTok(t, "CurOpTitleTok", SE_Tok_Op2)
    ElseIf GuildStage == 2
        SetTok(t, "CurOpTitleTok", SE_Tok_Op3)
    ElseIf GuildStage == 3
        SetTok(t, "CurOpTitleTok", SE_Tok_Op4)
    ElseIf GuildStage == 4
        SetTok(t, "CurOpTitleTok", SE_Tok_Op5)
    Else
        SetTok(t, "CurOpTitleTok", SE_Tok_OpDoneAll)
    EndIf

    If DeployedKioskRef != None
        SetTok(t, "KioskStatTok", SE_Tok_KioskDeployed)
    Else
        SetTok(t, "KioskStatTok", SE_Tok_KioskPacked)
    EndIf
    If bBrokerEnabled
        SetTok(t, "BrokerNpcTok", SE_Tok_BrokerOn)
    Else
        SetTok(t, "BrokerNpcTok", SE_Tok_BrokerOff)
    EndIf
    If IsRumorReady()
        SetTok(t, "RumorStatTok", SE_Tok_RumorReady)
    Else
        SetTok(t, "RumorStatTok", SE_Tok_RumorCool)
    EndIf

    If GuildStage >= 3
        SetTok(t, "RushAccessTok", SE_Tok_RushUnlocked)
    Else
        SetTok(t, "RushAccessTok", SE_Tok_RushLocked)
    EndIf

    If RushConGood >= 0
        SetTok(t, "RushStateTok", SE_Tok_RushActive)
        SetTok(t, "RushGoodTok", GoodTokens[RushConGood])
        SetTok(t, "RushDestTok", HubTokens[RushConDest])
        t.AddTextReplacementValue("RushQty", RushConQty)
        t.AddTextReplacementValue("RushBonus", RushConBonus)
        t.AddTextReplacementValue("RushHours", RushConHours)
    Else
        SetTok(t, "RushStateTok", SE_Tok_RushNone)
        SetTok(t, "RushGoodTok", SE_Tok_None)
        SetTok(t, "RushDestTok", SE_Tok_None)
        t.AddTextReplacementValue("RushQty", 0)
        t.AddTextReplacementValue("RushBonus", 0)
        t.AddTextReplacementValue("RushHours", 0)
    EndIf

    Int i = 0
    While i < 2
        SetTok(t, "RO" + i + "Good", GoodTokens[RushOfferGood[i]])
        SetTok(t, "RO" + i + "Dest", HubTokens[RushOfferDest[i]])
        t.AddTextReplacementValue("RO" + i + "Qty", RushOfferQty[i])
        t.AddTextReplacementValue("RO" + i + "Bonus", RushOfferBonus[i])
        i += 1
    EndWhile
EndFunction

; ============================================================================
; v1.5 3D Visual Commodity Catalog (CreateObject Workbench UI)
; ============================================================================

Function OpenVisualCatalog(Actor akPlayer)
    EnsureInitialized()
    If akPlayer == None || SE_Furn_ExchangeCatalog == None
        Debug.Notification("3D Visual Commodity Catalog unavailable.")
        Return
    EndIf

    Int hub = DetectCurrentHubIndex(akPlayer)
    If CatalogBeforeInv == None || CatalogBeforeInv.Length != 12
        CatalogBeforeInv = new Int[12]
    EndIf
    If CatalogActivePrice == None || CatalogActivePrice.Length != 12
        CatalogActivePrice = new Int[12]
    EndIf

    ; Sync live dynamic price tier globals (1=Cheap 72%, 2=Fair 100%, 3=High 135%, 4=Surge 175%)
    Int g = 0
    While g < 20
        Int tier = 2
        If hub >= 0
            Int baseP = BasePrices[g]
            Int liveP = GetBuyPrice(g, hub)
            Int pct = 100
            If baseP > 0
                pct = (liveP * 100) / baseP
            EndIf
            If pct <= 86
                tier = 1
            ElseIf pct <= 117
                tier = 2
            ElseIf pct <= 155
                tier = 3
            Else
                tier = 4
            EndIf
        EndIf
        If TierGlobals != None && g < TierGlobals.Length && TierGlobals[g] != None
            TierGlobals[g].SetValue(tier as Float)
        EndIf
        If g < 12
            Form cf = CommodityForms[g]
            If cf != None
                CatalogBeforeInv[g] = akPlayer.GetItemCount(cf)
            Else
                CatalogBeforeInv[g] = 0
            EndIf
            Int tPct = 100
            If tier == 1
                tPct = 72
            ElseIf tier == 3
                tPct = 135
            ElseIf tier == 4
                tPct = 175
            EndIf
            CatalogActivePrice[g] = (BasePrices[g] * tPct) / 100
        EndIf
        g += 1
    EndWhile

    If HiddenBenchRef == None
        HiddenBenchRef = akPlayer.PlaceAtMe(SE_Furn_ExchangeCatalog, 1, true, true, false)
    EndIf
    If HiddenBenchRef == None
        Debug.Notification("Could not open 3D Visual Commodity Catalog here.")
        Return
    EndIf

    HiddenBenchRef.MoveTo(akPlayer, 0.0, 0.0, -0.4, false)
    HiddenBenchRef.SetScale(0.001)
    HiddenBenchRef.EnableNoWait(false)
    If !HiddenBenchRef.Is3DLoaded()
        HiddenBenchRef.WaitFor3DLoad()
    EndIf

    If hub < 0
        Debug.Notification("3D Catalog: Deep space reference quotes (fly to any hub for live regional discounts).")
    EndIf

    RegisterForMenuOpenCloseEvent("IndustrialCraftingMenu")
    HiddenBenchRef.ShowCraftingMenu()
EndFunction

Event OnMenuOpenCloseEvent(string asMenuName, bool abOpening)
    If asMenuName != "IndustrialCraftingMenu" || abOpening
        Return
    EndIf
    UnregisterForMenuOpenCloseEvent("IndustrialCraftingMenu")
    If HiddenBenchRef != None
        HiddenBenchRef.DisableNoWait(false)
    EndIf

    Actor p = Game.GetPlayer()
    If p == None || CatalogBeforeInv == None || CatalogBeforeInv.Length != 12
        Return
    EndIf

    SpaceshipReference home = Game.GetPlayerHomeSpaceShip()
    Int hub = DetectCurrentHubIndex(p)
    Int loadedToShip = 0
    Int totalBought = 0

    Int g = 0
    While g < 12
        Form f = CommodityForms[g]
        If f != None
            Int nowInv = p.GetItemCount(f)
            Int delta = nowInv - CatalogBeforeInv[g]
            If delta > 0
                totalBought += delta
                TotalTrades += 1
                Int prevOwn = GetOwnedCountFast(g, p, home) - delta
                If prevOwn < 0
                    prevOwn = 0
                EndIf
                Int unitCost = CatalogActivePrice[g]
                If (prevOwn + delta) > 0
                    AvgCost[g] = ((prevOwn * AvgCost[g]) + (delta * unitCost)) / (prevOwn + delta)
                EndIf
                If hub >= 0
                    SetStock(g, hub, GetStock(g, hub) - delta)
                EndIf
                If home != None
                    Float freeKg = home.GetShipMaxCargoWeight() - home.GetWeightInContainer()
                    Float wt = UnitWeights[g]
                    If wt < 0.1
                        wt = 0.1
                    EndIf
                    Int fit = (freeKg / wt) as Int
                    If fit > delta
                        fit = delta
                    EndIf
                    If fit > 0
                        p.RemoveItem(f, fit, true)
                        home.AddItem(f, fit, true)
                        loadedToShip += fit
                    EndIf
                EndIf
            EndIf
        EndIf
        g += 1
    EndWhile

    If totalBought > 0
        MarketStateVersion += 1
        bTokensPrimed = false
        bBrokerTokensPrimed = false
        SyncExchangeGlobals()
        If loadedToShip > 0
            Debug.Notification("Galactic Exchange: Loaded " + loadedToShip + " purchased Trade Crate(s) into Home Ship Hold!")
        EndIf
    EndIf
EndEvent
