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

; ============================================================================
; Init, Save Reload & 24h Dynamic Market Simulation
; ============================================================================

Event OnQuestInit()
    EnsureInitialized()
    EnsureStarterSlate()
    RegisterHooks()
    RefreshFrontierSynergy()
    SyncExchangeGlobals()
    StartTimerGameTime(24.0, 1)
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    bTokensPrimed = false
    bCharterChecked = false
    LastRoutesVersion = 0
    LastHubSheetVersion = 0
    LastHubSheetIdx = -1
    EnsureInitialized()
    EnsureStarterSlate()
    RegisterHooks()
    RefreshFrontierSynergy()
    SyncExchangeGlobals()
EndEvent

Function RegisterHooks()
    Actor p = Game.GetPlayer()
    If p != None
        RegisterForRemoteEvent(p, "OnPlayerLoadGame")
    EndIf
    If HiddenTerminalRef != None
        RegisterForRemoteEvent(HiddenTerminalRef, "OnTerminalMenuItemRun")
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
    If aiGood == 10 && aiHub != 6 && Utility.RandomInt(1, 100) <= 35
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
    Int pr = (mid * (100 - fee + charterBonus + roleBonus)) / 100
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
    If (totalOwn - qty) <= 0
        AvgCost[aiGood] = 0
    EndIf
    LastFeedbackCode = 7 ; Sold
    Debug.Notification("Sold " + qty + "x unit(s) for " + payout + " cr (Net: " + profit + " cr).")
    ApplyTradeRisk(akPlayer, aiGood, hub, payout)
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
    Bool soldContraband = false
    Int g = 0
    While g < 12
        Form f = CommodityForms[g]
        If f != None
            Int cnt = home.GetItemCount(f)
            If cnt > 0
                home.RemoveItem(f, cnt, false)
                Int payout = cnt * GetSellPrice(g, hub)
                totalPayout += payout
                totalCrates += cnt
                If g == 10
                    soldContraband = true
                EndIf
                SetStock(g, hub, GetStock(g, hub) + cnt)
                NetProfit += payout - (cnt * AvgCost[g])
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
        LastFeedbackCode = 9 ; QuickSold
        Debug.Notification("Quick-sold " + totalCrates + " Trade Crate(s) for " + totalPayout + " cr!")
        Int riskGood = -1
        If soldContraband
            riskGood = 10
        EndIf
        ApplyTradeRisk(akPlayer, riskGood, hub, totalPayout)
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
    Int totalPay = saleVal + ActiveConBonus
    akPlayer.AddItem(Credits001, totalPay, false)
    NetProfit += ActiveConBonus + (saleVal - (ActiveConQty * AvgCost[ActiveConGood]))
    TotalRevenue += totalPay
    ContractsDone += 1
    MarketStateVersion += 1
    ActiveConGood = -1
    ActiveConHours = 0
    LastFeedbackCode = 12 ; ConDelivered
    Debug.Notification("Contract delivered! Earned " + totalPay + " cr (includes +" + ActiveConBonus + " cr bonus)!")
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
    EndIf
    StartTimer(0.05, 1)
EndFunction

Event OnTimer(Int aiTimerID)
    If aiTimerID == 1
        OpenTerminalOS(Game.GetPlayer())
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
        HiddenTerminalRef.WaitFor3DLoad()
    EndIf

    Int hub = DetectCurrentHubIndex(akPlayer)
    SpaceshipReference home = Game.GetPlayerHomeSpaceShip()
    LastFeedbackCode = 0
    RefreshFrontierSynergy()

    Bool ok = false
    If !bTokensPrimed
        PopulateAllTokensFast(HiddenTerminalRef, akPlayer, hub, home)
        bTokensPrimed = true
        ok = HiddenTerminalRef.Activate(akPlayer, true)
    Else
        PopulateDesktopTokensFast(HiddenTerminalRef, akPlayer, hub, home)
        ok = HiddenTerminalRef.Activate(akPlayer, true)
        If ok
            PopulateSubpageOnlyFast(HiddenTerminalRef, akPlayer, hub, home)
        EndIf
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
        Int sp = (mid * (100 - fee + charterBonus + roleBonus)) / 100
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
            Int sp = (mid * (100 - fee + charterBonus + roleBonus)) / 100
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

    Int r = 0
    While r < 5
        If topProf[r] > 0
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
        Int sp = (mid * (100 - fee + charterBonus + roleBonus)) / 100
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
    If akSender != HiddenTerminalRef && akTerminalRef != HiddenTerminalRef
        Return
    EndIf
    ObjectReference tRef = akTerminalRef
    If tRef == None
        tRef = HiddenTerminalRef
    EndIf
    Actor p = Game.GetPlayer()
    If tRef == None || p == None
        Return
    EndIf

    If auiMenuItemID == 103
        QuickSellAllCrates(p)
        PopulateSubpageTokens(tRef, p)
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
