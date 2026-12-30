ScriptName SD_DossierQuestScript Extends Quest
{Central controller for Starfield Dossier: grants reusable Personal Dossier Slate, tracks live companion affinity changes, and renders 6 live diagnostic pages.}

Group CoreForms
    Potion Property SD_PersonalDossierSlate Auto Const
    Message Property SD_Msg_MainMenu Auto Const
    Message Property SD_Msg_Settings Auto Const
    MiscObject Property Credits001 Auto Const
EndGroup

Group ActorValues
    ActorValue Property AV_Health Auto Const
    ActorValue Property AV_Oxygen Auto Const
    ActorValue Property AV_SpeedMult Auto Const
    ActorValue Property AV_CarryWeight Auto Const
    ActorValue Property AV_DamageResist Auto Const
    ActorValue Property AV_EnergyResist Auto Const
    ActorValue Property AV_EMResist Auto Const
    ActorValue Property AV_EnvThermal Auto Const
    ActorValue Property AV_EnvCorrosive Auto Const
    ActorValue Property AV_EnvAirborne Auto Const
    ActorValue Property AV_EnvRadiation Auto Const
    ActorValue Property AV_PersuasionMult Auto Const
    ActorValue Property AV_XPBonusMult Auto Const
    ActorValue Property AV_SneakAttackMult Auto Const
    ActorValue Property AV_OxygenUseMult Auto Const
    ActorValue Property AV_UnityCount Auto Const
    ActorValue Property AV_Experience Auto Const
EndGroup

Group ShipActorValues
    ActorValue Property AV_ShieldMaxHealth Auto Const
    ActorValue Property AV_ShipReactorPower Auto Const
    ActorValue Property AV_ShipGravMaxDist Auto Const
    ActorValue Property AV_ShipCrewSlots Auto Const
EndGroup

Group CompanionForms
    ActorValue Property AV_COM_Affinity Auto Const
    ActorValue Property AV_COM_AffinityLevel Auto Const
    ActorValue Property AV_COM_AngerLevel Auto Const
    GlobalVariable Property GLOB_AffinityFriendship Auto Const
    GlobalVariable Property GLOB_AffinityAffection Auto Const
    GlobalVariable Property GLOB_AffinityCommitment Auto Const
    Actor Property SarahRef Auto Const
    Actor Property SamRef Auto Const
    Actor Property BarrettRef Auto Const
    Actor Property AndrejaRef Auto Const
EndGroup

Group FactionsAndPerks
    Faction Property FAC_Constellation Auto Const
    Faction Property FAC_UCVanguard Auto Const
    Faction Property FAC_PlayerVanguard Auto Const
    Faction Property FAC_UCSysDef Auto Const
    Faction Property FAC_Freestar Auto Const
    Faction Property FAC_FreestarRangers Auto Const
    Faction Property FAC_Ryujin Auto Const
    Faction Property FAC_Varuun Auto Const
    Faction Property CRIME_UC Auto Const
    Faction Property CRIME_Freestar Auto Const
    Faction Property CRIME_CrimsonFleet Auto Const
    Perk Property PERK_UC Auto Const
    Perk Property PERK_UCVanguard Auto Const
    Perk Property PERK_UCSysDef Auto Const
    Perk Property PERK_Freestar Auto Const
    Perk Property PERK_CrimsonFleet Auto Const
    Perk Property PERK_Ryujin Auto Const
    Perk Property PERK_Starborn Auto Const
EndGroup

Group PermanentEffectLists
    Perk[] Property TraitPerks Auto Const
    Perk[] Property SingleMagPerks Auto Const
    Perk[] Property MagEnhancePerks Auto Const
    Perk[] Property MagNeonPerks Auto Const
    Perk[] Property MagNewAtlantisPerks Auto Const
    Perk[] Property MagNasaPerks Auto Const
    Perk[] Property MagStarshipPerks Auto Const
EndGroup

Group TerminalUI
    Form Property SD_Term_Constellation Auto Const
    Form Property SD_Term_UC Auto Const
    Form Property SD_Term_Ryujin Auto Const
    Form Property SD_Term_Freestar Auto Const
    Form Property SD_Term_NASA Auto Const
    Form Property SD_Term_CrimsonFleet Auto Const
    Form Property SD_Term_Slayton Auto Const
EndGroup

Group StatusTokens
    Message Property SD_Tok_Active Auto Const
    Message Property SD_Tok_Inactive Auto Const
    Message Property SD_Tok_Member Auto Const
    Message Property SD_Tok_Allied Auto Const
    Message Property SD_Tok_Outsider Auto Const
    Message Property SD_Tok_Calm Auto Const
    Message Property SD_Tok_Angry Auto Const
    Message Property SD_Tok_Neutral Auto Const
    Message Property SD_Tok_Friend Auto Const
    Message Property SD_Tok_Affection Auto Const
    Message Property SD_Tok_Commit Auto Const
    Message Property SD_Tok_On Auto Const
    Message Property SD_Tok_Off Auto Const
    Message Property SD_Tok_Assigned Auto Const
    Message Property SD_Tok_Constellation Auto Const
    Message Property SD_Tok_UC Auto Const
    Message Property SD_Tok_Ryujin Auto Const
    Message Property SD_Tok_Freestar Auto Const
    Message Property SD_Tok_NASA Auto Const
    Message Property SD_Tok_CrimsonFleet Auto Const
    Message Property SD_Tok_Slayton Auto Const
    Message Property SD_Tok_NoTraits Auto Const
    Message Property SD_Tok_EmptyLine Auto Const
    Message Property SD_Tok_Unlocked Auto Const
    Message Property SD_Tok_NotFound Auto Const
    Message Property SD_Tok_OnCrew Auto Const
    Message Property SD_Tok_NotCrew Auto Const
    Message[] Property TraitDescTokens Auto Const
EndGroup

Group TitleAndUniformTokens
    Message Property SD_Tok_TitleIndep Auto Const
    Message Property SD_Tok_TitleConst Auto Const
    Message Property SD_Tok_TitleVanguard Auto Const
    Message Property SD_Tok_TitleCitizen1 Auto Const
    Message Property SD_Tok_TitleClassOne Auto Const
    Message Property SD_Tok_TitleSysDef Auto Const
    Message Property SD_Tok_TitleDeputy Auto Const
    Message Property SD_Tok_TitleRanger Auto Const
    Message Property SD_Tok_TitleRyujin Auto Const
    Message Property SD_Tok_TitleRyujinSr Auto Const
    Message Property SD_Tok_TitleFleet Auto Const
    Message Property SD_Tok_TitleMantis Auto Const
    Message Property SD_Tok_TitleStarborn Auto Const
    Message Property SD_Tok_TitleGuildMaster Auto Const
    Message Property SD_Tok_TitleNone Auto Const
    Message Property SD_Tok_UniCivilian Auto Const
    Message Property SD_Tok_UniRanger Auto Const
    Message Property SD_Tok_UniVanguard Auto Const
    Message Property SD_Tok_UniSysDef Auto Const
    Message Property SD_Tok_UniConst Auto Const
    Message Property SD_Tok_UniRyujin Auto Const
    Message Property SD_Tok_UniFleet Auto Const
    Message Property SD_Tok_UniMantis Auto Const
    Message Property SD_Tok_UniStarborn Auto Const
    Message Property SD_Tok_UniMatchYes Auto Const
    Message Property SD_Tok_UniMatchNo Auto Const
    Message Property SD_Tok_UniDisguise Auto Const
EndGroup

Bool bSlateGranted = false
Bool bShowFullMagChecklist = false
Bool bAffinityAlertsDisabled = false
Float[] LastCompAffinity

Int ThemeIndex = 1
Bool bUseClassicPopup = false
ObjectReference HiddenTerminalRef
Int HiddenTerminalTheme = -1
Int HiddenTerminalVersion = 0
Bool bTokensPrimed = false
Int LastMagCount = -1
Int LastNGCount = -1

; ============================================================================
; Init, Save Reload & Live Affinity Event Hook
; ============================================================================

Event OnQuestInit()
    EnsureInitialized()
    EnsureStarterSlate()
    RegisterHooks()
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    bTokensPrimed = false
    LastMagCount = -1
    LastNGCount = -1
    EnsureInitialized()
    EnsureStarterSlate()
    RegisterHooks()
    StartTimer(1.5, 9)
EndEvent

Event Actor.OnLocationChange(Actor akSender, Location akOldLoc, Location akNewLoc)
    StartTimer(1.5, 9)
EndEvent

Function PreWarmHiddenTerminal()
    Actor p = Game.GetPlayer()
    If p == None || HiddenTerminalRef == None || Utility.IsGameMenuPaused()
        Return
    EndIf
    Cell pCell = p.GetParentCell()
    If pCell == None
        Return
    EndIf
    If HiddenTerminalRef.IsDisabled() || !HiddenTerminalRef.Is3DLoaded() || HiddenTerminalRef.GetParentCell() != pCell || HiddenTerminalRef.GetDistance(p) > 150.0
        HiddenTerminalRef.MoveTo(p, 0.0, 0.0, -0.4, false)
        HiddenTerminalRef.SetScale(0.001)
        HiddenTerminalRef.EnableNoWait(false)
    EndIf
EndFunction

Function EnsureInitialized()
    If LastCompAffinity == None || LastCompAffinity.Length != 4
        LastCompAffinity = new Float[4]
        SnapshotCompanions()
    EndIf
EndFunction

Function EnsureStarterSlate()
    If bSlateGranted
        Return
    EndIf

    Actor player = Game.GetPlayer()
    If player == None || SD_PersonalDossierSlate == None
        Return
    EndIf

    player.AddItem(SD_PersonalDossierSlate, 1, true)
    bSlateGranted = true
    Debug.Notification("Starfield Dossier: Personal Dossier Slate added to Aid inventory (bind to Favorites for quick access).")
EndFunction

Function RegisterHooks()
    Actor player = Game.GetPlayer()
    If player != None
        RegisterForRemoteEvent(player, "OnPlayerLoadGame")
        RegisterForRemoteEvent(player, "OnLocationChange")
    EndIf

    If SarahRef != None
        RegisterForRemoteEvent(SarahRef, "OnAffinityEvent")
    EndIf
    If SamRef != None
        RegisterForRemoteEvent(SamRef, "OnAffinityEvent")
    EndIf
    If BarrettRef != None
        RegisterForRemoteEvent(BarrettRef, "OnAffinityEvent")
    EndIf
    If AndrejaRef != None
        RegisterForRemoteEvent(AndrejaRef, "OnAffinityEvent")
    EndIf
    If HiddenTerminalRef != None
        RegisterForRemoteEvent(HiddenTerminalRef, "OnTerminalMenuItemRun")
    EndIf
EndFunction

Function SnapshotCompanions()
    If AV_COM_Affinity == None
        Return
    EndIf
    If SarahRef != None
        LastCompAffinity[0] = SarahRef.GetValue(AV_COM_Affinity)
    EndIf
    If SamRef != None
        LastCompAffinity[1] = SamRef.GetValue(AV_COM_Affinity)
    EndIf
    If BarrettRef != None
        LastCompAffinity[2] = BarrettRef.GetValue(AV_COM_Affinity)
    EndIf
    If AndrejaRef != None
        LastCompAffinity[3] = AndrejaRef.GetValue(AV_COM_Affinity)
    EndIf
EndFunction

Actor Function GetCompanionByIndex(Int aiIdx)
    If aiIdx == 0
        Return SarahRef
    ElseIf aiIdx == 1
        Return SamRef
    ElseIf aiIdx == 2
        Return BarrettRef
    ElseIf aiIdx == 3
        Return AndrejaRef
    EndIf
    Return None
EndFunction

String Function GetCompanionNameByIndex(Int aiIdx)
    If aiIdx == 0
        Return "Sarah Morgan"
    ElseIf aiIdx == 1
        Return "Sam Coe"
    ElseIf aiIdx == 2
        Return "Barrett"
    ElseIf aiIdx == 3
        Return "Andreja"
    EndIf
    Return "Companion"
EndFunction

Int Function GetCompanionIndex(Actor akActor)
    If akActor == SarahRef
        Return 0
    ElseIf akActor == SamRef
        Return 1
    ElseIf akActor == BarrettRef
        Return 2
    ElseIf akActor == AndrejaRef
        Return 3
    EndIf
    Return -1
EndFunction

Event Actor.OnAffinityEvent(Actor akSender, AffinityEvent akAffinityEvent, ActorValue akActorValue, GlobalVariable akReactionValue, ObjectReference akTarget)
    EnsureInitialized()
    If AV_COM_Affinity == None
        Return
    EndIf

    Int idx = GetCompanionIndex(akSender)
    If idx < 0
        Return
    EndIf

    Float cur = akSender.GetValue(AV_COM_Affinity)
    Float prev = LastCompAffinity[idx]
    Float delta = cur - prev
    LastCompAffinity[idx] = cur

    If !bAffinityAlertsDisabled
        String cName = GetCompanionNameByIndex(idx)
        String nextGoal = GetNextMilestoneText(cur)
        Int dInt = delta as Int
        Int cInt = cur as Int

        If dInt > 0
            Debug.Notification(cName + ": +" + dInt + " Affinity (Total: " + cInt + nextGoal + ")")
        ElseIf dInt < 0
            Debug.Notification(cName + ": " + dInt + " Affinity (Total: " + cInt + nextGoal + ")")
        Else
            Debug.Notification(cName + " reacted (Affinity: " + cInt + nextGoal + ")")
        EndIf
    EndIf
EndEvent

String Function GetNextMilestoneText(Float afAff)
    Float t1 = 100.0
    Float t2 = 500.0
    Float t3 = 1000.0
    If GLOB_AffinityFriendship != None
        t1 = GLOB_AffinityFriendship.GetValue()
    EndIf
    If GLOB_AffinityAffection != None
        t2 = GLOB_AffinityAffection.GetValue()
    EndIf
    If GLOB_AffinityCommitment != None
        t3 = GLOB_AffinityCommitment.GetValue()
    EndIf

    If afAff < t1
        Return " / " + (t1 as Int) + " Friend"
    ElseIf afAff < t2
        Return " / " + (t2 as Int) + " Affection"
    ElseIf afAff < t3
        Return " / " + (t3 as Int) + " Commit"
    EndIf
    Return " (Max Tier)"
EndFunction

; ============================================================================
; Main Menu: Full-Screen Terminal OS (Default) & Classic Popup Fallback
; ============================================================================

Function RequestOpenDossier(Actor akPlayer)
    EnsureInitialized()
    If akPlayer == None
        Return
    EndIf

    If bUseClassicPopup || GetTerminalFormByTheme(ThemeIndex) == None
        OpenClassicDossierMenu(akPlayer)
        Return
    EndIf

    If Utility.IsGameMenuPaused()
        Debug.Notification("Personal Dossier ready - close Inventory to open! (Tip: Favorite it for 1-key instant open.)")
        StartTimer(0.05, 1)
    Else
        OpenTerminalOS(akPlayer)
    EndIf
EndFunction

Event OnTimer(Int aiTimerID)
    If aiTimerID == 1
        OpenTerminalOS(Game.GetPlayer())
    ElseIf aiTimerID == 9
        PreWarmHiddenTerminal()
    ElseIf aiTimerID == 2
        ; Keep cached terminal warm & 3D-loaded at 0.001 scale for instant reopen
    EndIf
EndEvent

Function OpenDossierMenu(Actor akPlayer)
    EnsureInitialized()
    If akPlayer == None
        Return
    EndIf

    If !bUseClassicPopup && GetTerminalFormByTheme(ThemeIndex) != None
        OpenTerminalOS(akPlayer)
        Return
    EndIf

    OpenClassicDossierMenu(akPlayer)
EndFunction

Function OpenClassicDossierMenu(Actor akPlayer)
    If akPlayer == None || SD_Msg_MainMenu == None
        Return
    EndIf

    Bool keepOpen = true
    While keepOpen
        Float ngCount = 0.0
        If AV_UnityCount != None
            ngCount = akPlayer.GetValue(AV_UnityCount)
        EndIf

        Int choice = SD_Msg_MainMenu.Show(akPlayer.GetLevel() as Float, ngCount)
        If choice == 0
            ShowCoreStatsReport(akPlayer)
        ElseIf choice == 1
            ShowPermanentEffectsReport(akPlayer)
        ElseIf choice == 2
            ShowFactionStandingReport(akPlayer)
        ElseIf choice == 3
            ShowCompanionAffinityReport()
        ElseIf choice == 4
            ShowShipAndCrewReport()
        ElseIf choice == 5
            ShowCareerSnapshotReport(akPlayer)
        ElseIf choice == 6
            OpenSettingsMenu()
            If !bUseClassicPopup
                keepOpen = false
            EndIf
        Else
            keepOpen = false
        EndIf
    EndWhile
EndFunction

Form Function GetTerminalFormByTheme(Int aiTheme)
    If aiTheme == 1 && SD_Term_UC != None
        Return SD_Term_UC
    ElseIf aiTheme == 2 && SD_Term_Ryujin != None
        Return SD_Term_Ryujin
    ElseIf aiTheme == 3 && SD_Term_Freestar != None
        Return SD_Term_Freestar
    ElseIf aiTheme == 4 && SD_Term_NASA != None
        Return SD_Term_NASA
    ElseIf aiTheme == 5 && SD_Term_CrimsonFleet != None
        Return SD_Term_CrimsonFleet
    ElseIf aiTheme == 6 && SD_Term_Slayton != None
        Return SD_Term_Slayton
    EndIf
    Return SD_Term_Constellation
EndFunction

Message Function GetThemeNameToken(Int aiTheme)
    If aiTheme == 1 && SD_Tok_UC != None
        Return SD_Tok_UC
    ElseIf aiTheme == 2 && SD_Tok_Ryujin != None
        Return SD_Tok_Ryujin
    ElseIf aiTheme == 3 && SD_Tok_Freestar != None
        Return SD_Tok_Freestar
    ElseIf aiTheme == 4 && SD_Tok_NASA != None
        Return SD_Tok_NASA
    ElseIf aiTheme == 5 && SD_Tok_CrimsonFleet != None
        Return SD_Tok_CrimsonFleet
    ElseIf aiTheme == 6 && SD_Tok_Slayton != None
        Return SD_Tok_Slayton
    EndIf
    Return SD_Tok_Constellation
EndFunction

Function OpenTerminalOS(Actor akPlayer)
    If akPlayer == None
        Return
    EndIf

    Form termForm = GetTerminalFormByTheme(ThemeIndex)
    If termForm == None
        OpenClassicDossierMenu(akPlayer)
        Return
    EndIf

    If HiddenTerminalRef != None && (HiddenTerminalTheme != ThemeIndex || HiddenTerminalVersion < 3)
        UnregisterForRemoteEvent(HiddenTerminalRef, "OnTerminalMenuItemRun")
        HiddenTerminalRef.DisableNoWait(false)
        HiddenTerminalRef.Delete()
        HiddenTerminalRef = None
        bTokensPrimed = false
        LastMagCount = -1
        LastNGCount = -1
    EndIf

    Bool needsWarmup = false
    If HiddenTerminalRef == None
        HiddenTerminalRef = akPlayer.PlaceAtMe(termForm, 1, true, false, false)
        HiddenTerminalTheme = ThemeIndex
        HiddenTerminalVersion = 3
        needsWarmup = true
        If HiddenTerminalRef != None
            RegisterForRemoteEvent(HiddenTerminalRef, "OnTerminalMenuItemRun")
        EndIf
    EndIf

    If HiddenTerminalRef == None
        Debug.Notification("Could not open Dossier Terminal - opening Classic Dossier view.")
        OpenClassicDossierMenu(akPlayer)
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

    PopulateDesktopTokens(HiddenTerminalRef, akPlayer)
    Bool ok = HiddenTerminalRef.Activate(akPlayer, true)
    If ok
        PopulateSubpageTokens(HiddenTerminalRef, akPlayer)
        bTokensPrimed = true
    EndIf

    If !ok
        Debug.Notification("Terminal OS blocked here (e.g. seated/menu) - opening Classic Dossier view.")
        OpenClassicDossierMenu(akPlayer)
    EndIf
EndFunction

Event ObjectReference.OnTerminalMenuItemRun(ObjectReference akSender, int auiMenuItemID, TerminalMenu akTerminalBase, ObjectReference akTerminalRef)
    If akSender != HiddenTerminalRef && akTerminalRef != HiddenTerminalRef
        Return
    EndIf

    ObjectReference tRef = akTerminalRef
    If tRef == None
        tRef = HiddenTerminalRef
    EndIf

    If auiMenuItemID == 101
        bAffinityAlertsDisabled = !bAffinityAlertsDisabled
        If bAffinityAlertsDisabled
            If tRef != None && SD_Tok_Off != None
                tRef.AddTextReplacementData("AlertsState", SD_Tok_Off)
            EndIf
            Debug.Notification("Dossier Affinity Alerts: OFF.")
        Else
            If tRef != None && SD_Tok_On != None
                tRef.AddTextReplacementData("AlertsState", SD_Tok_On)
            EndIf
            Debug.Notification("Dossier Affinity Alerts: ON.")
        EndIf
    ElseIf auiMenuItemID >= 201 && auiMenuItemID <= 207
        ThemeIndex = auiMenuItemID - 201
        Message thTok = GetThemeNameToken(ThemeIndex)
        If tRef != None && thTok != None
            tRef.AddTextReplacementData("ThemeName", thTok)
        EndIf
        Debug.Notification("OS Theme updated! Reopen Personal Dossier Slate to view the new color theme.")
    ElseIf auiMenuItemID == 301
        bUseClassicPopup = true
        Debug.Notification("Switched to Classic MessageBox Mode. Reopen the slate (switch back in Settings anytime).")
    EndIf
EndEvent

Function PopulateTerminalTokens(ObjectReference t, Actor p)
    PopulateDesktopTokens(t, p)
    PopulateSubpageTokens(t, p)
EndFunction

Function PopulateDesktopTokens(ObjectReference t, Actor p)
    If t == None || p == None
        Return
    EndIf

    ; Header / Settings (only tokens visible on opening Desktop)
    Message thTok = GetThemeNameToken(ThemeIndex)
    If thTok != None
        t.AddTextReplacementData("ThemeName", thTok)
    EndIf
    If bAffinityAlertsDisabled && SD_Tok_Off != None
        t.AddTextReplacementData("AlertsState", SD_Tok_Off)
    ElseIf SD_Tok_On != None
        t.AddTextReplacementData("AlertsState", SD_Tok_On)
    EndIf

    Int credits = 0
    If Credits001 != None
        credits = p.GetItemCount(Credits001)
    EndIf
    Int ng = 0
    If AV_UnityCount != None
        ng = p.GetValue(AV_UnityCount) as Int
    EndIf
    Int totalMags = Game.QueryStat("Magazines Found")

    Int lvl = p.GetLevel()
    Int xpThis = Game.GetXPForLevel(lvl)
    Int xpNext = Game.GetXPForLevel(lvl + 1)
    Int xpSpan = xpNext - xpThis
    If xpSpan < 1
        xpSpan = 1
    EndIf
    Int rawXP = 0
    If AV_Experience != None
        rawXP = p.GetValue(AV_Experience) as Int
    EndIf
    Int xpInLevel = rawXP
    If xpThis > 0 && rawXP >= xpThis && rawXP < xpNext
        xpInLevel = rawXP - xpThis
    EndIf
    If xpInLevel < 0
        xpInLevel = 0
    ElseIf xpInLevel > xpSpan
        xpInLevel = xpSpan
    EndIf
    Int xpToNext = xpSpan - xpInLevel
    If xpToNext < 0
        xpToNext = 0
    EndIf
    Int xpPct = (xpInLevel * 100) / xpSpan

    t.AddTextReplacementValue("Level", lvl)
    t.AddTextReplacementValue("XPCur", xpInLevel)
    t.AddTextReplacementValue("XPSpan", xpSpan)
    t.AddTextReplacementValue("XPToNext", xpToNext)
    t.AddTextReplacementValue("XPPct", xpPct)
    t.AddTextReplacementValue("NGPlus", ng)
    t.AddTextReplacementValue("Credits", credits)
    t.AddTextReplacementValue("TotalMags", totalMags)

    PopulateTitleAndUniformTokens(t, p, ng)
EndFunction

Function PopulateSubpageTokens(ObjectReference t, Actor p)
    If t == None || p == None
        Return
    EndIf

    ; Core Stats
    If AV_Health != None
        t.AddTextReplacementValue("Health", p.GetValue(AV_Health) as Int)
        t.AddTextReplacementValue("HealthBase", p.GetBaseValue(AV_Health) as Int)
    EndIf
    If AV_Oxygen != None
        t.AddTextReplacementValue("Oxygen", p.GetValue(AV_Oxygen) as Int)
        t.AddTextReplacementValue("OxygenBase", p.GetBaseValue(AV_Oxygen) as Int)
    EndIf
    If AV_CarryWeight != None
        t.AddTextReplacementValue("CarryUsed", p.GetWeightInContainer() as Int)
        t.AddTextReplacementValue("CarryMax", p.GetValue(AV_CarryWeight) as Int)
        t.AddTextReplacementValue("CarryBase", p.GetBaseValue(AV_CarryWeight) as Int)
    EndIf
    If AV_SpeedMult != None
        t.AddTextReplacementValue("SpeedPct", p.GetValue(AV_SpeedMult) as Int)
    EndIf
    If AV_DamageResist != None
        t.AddTextReplacementValue("ResPhys", p.GetValue(AV_DamageResist) as Int)
    EndIf
    If AV_EnergyResist != None
        t.AddTextReplacementValue("ResEng", p.GetValue(AV_EnergyResist) as Int)
    EndIf
    If AV_EMResist != None
        t.AddTextReplacementValue("ResEM", p.GetValue(AV_EMResist) as Int)
    EndIf
    If AV_EnvThermal != None
        t.AddTextReplacementValue("EnvTherm", p.GetValue(AV_EnvThermal) as Int)
    EndIf
    If AV_EnvCorrosive != None
        t.AddTextReplacementValue("EnvCorr", p.GetValue(AV_EnvCorrosive) as Int)
    EndIf
    If AV_EnvAirborne != None
        t.AddTextReplacementValue("EnvAir", p.GetValue(AV_EnvAirborne) as Int)
    EndIf
    If AV_EnvRadiation != None
        t.AddTextReplacementValue("EnvRad", p.GetValue(AV_EnvRadiation) as Int)
    EndIf
    If AV_PersuasionMult != None
        t.AddTextReplacementValue("PersuasionPct", (p.GetValue(AV_PersuasionMult) * 100.0) as Int)
    EndIf
    If AV_XPBonusMult != None
        t.AddTextReplacementValue("XPPct", (p.GetValue(AV_XPBonusMult) * 100.0) as Int)
    EndIf
    If AV_SneakAttackMult != None
        t.AddTextReplacementValue("SneakPct", (p.GetValue(AV_SneakAttackMult) * 100.0) as Int)
    EndIf
    If AV_OxygenUseMult != None
        t.AddTextReplacementValue("O2DrainPct", (p.GetValue(AV_OxygenUseMult) * 100.0) as Int)
    EndIf

    ; Multi-Issue & Stacking Skill Magazines (skip 51 HasPerk calls unless total changed)
    Int curMags = Game.QueryStat("Magazines Found")
    If curMags != LastMagCount
        t.AddTextReplacementValue("MagEnhance", AppendMultiMagLine(p, MagEnhancePerks, "", 5, ""))
        t.AddTextReplacementValue("MagNeon", AppendMultiMagLine(p, MagNeonPerks, "", 5, ""))
        t.AddTextReplacementValue("MagAtlantis", AppendMultiMagLine(p, MagNewAtlantisPerks, "", 5, ""))
        t.AddTextReplacementValue("MagNasa", AppendMultiMagLine(p, MagNasaPerks, "", 10, ""))
        t.AddTextReplacementValue("MagStarship", AppendMultiMagLine(p, MagStarshipPerks, "", 10, ""))

        ; 16 Stacking Skill Magazine Series (plain-English UNLOCKED / Not found)
        If SingleMagPerks != None
            Int mi = 0
            While mi < SingleMagPerks.Length
                If SingleMagPerks[mi] != None && p.HasPerk(SingleMagPerks[mi])
                    If SD_Tok_Unlocked != None
                        t.AddTextReplacementData("SMag" + mi, SD_Tok_Unlocked)
                    ElseIf SD_Tok_Active != None
                        t.AddTextReplacementData("SMag" + mi, SD_Tok_Active)
                    EndIf
                ElseIf SD_Tok_NotFound != None
                    t.AddTextReplacementData("SMag" + mi, SD_Tok_NotFound)
                ElseIf SD_Tok_Inactive != None
                    t.AddTextReplacementData("SMag" + mi, SD_Tok_Inactive)
                EndIf
                mi += 1
            EndWhile
        EndIf
        LastMagCount = curMags
    EndIf

    ; Active Character Traits (skip 17 HasPerk calls unless NG+ changed)
    Int curNG = 0
    If AV_UnityCount != None
        curNG = p.GetValue(AV_UnityCount) as Int
    EndIf
    If curNG != LastNGCount
        Int activeTraitCount = 0
        Message slot0 = SD_Tok_NoTraits
        Message slot1 = SD_Tok_EmptyLine
        Message slot2 = SD_Tok_EmptyLine
        If TraitPerks != None
            Int ti = 0
            While ti < TraitPerks.Length
                If TraitPerks[ti] != None && p.HasPerk(TraitPerks[ti])
                    Message descTok = SD_Tok_Active
                    If TraitDescTokens != None && ti < TraitDescTokens.Length && TraitDescTokens[ti] != None
                        descTok = TraitDescTokens[ti]
                    EndIf
                    If activeTraitCount == 0
                        slot0 = descTok
                    ElseIf activeTraitCount == 1
                        slot1 = descTok
                    ElseIf activeTraitCount == 2
                        slot2 = descTok
                    EndIf
                    activeTraitCount += 1
                EndIf
                ti += 1
            EndWhile
        EndIf
        t.AddTextReplacementValue("ActiveTraitCount", activeTraitCount)
        If slot0 != None
            t.AddTextReplacementData("MyTrait0", slot0)
        EndIf
        If slot1 != None
            t.AddTextReplacementData("MyTrait1", slot1)
        EndIf
        If slot2 != None
            t.AddTextReplacementData("MyTrait2", slot2)
        EndIf
        LastNGCount = curNG
    EndIf

    ; Factions & Bounties
    SetFactionStatusToken(t, p, "Fac0", FAC_Constellation, None)
    SetFactionStatusToken(t, p, "Fac1", None, PERK_UC)
    SetFactionStatusToken(t, p, "Fac2", FAC_PlayerVanguard, PERK_UCVanguard)
    SetFactionStatusToken(t, p, "Fac3", FAC_UCSysDef, PERK_UCSysDef)
    SetFactionStatusToken(t, p, "Fac4", FAC_Freestar, PERK_Freestar)
    SetFactionStatusToken(t, p, "Fac5", FAC_FreestarRangers, None)
    SetFactionStatusToken(t, p, "Fac6", None, PERK_CrimsonFleet)
    SetFactionStatusToken(t, p, "Fac7", FAC_Ryujin, PERK_Ryujin)
    SetFactionStatusToken(t, p, "Fac8", FAC_Varuun, None)
    SetFactionStatusToken(t, p, "Fac9", None, PERK_Starborn)

    If CRIME_UC != None
        t.AddTextReplacementValue("BountyUC", CRIME_UC.GetCrimeGold())
    EndIf
    If CRIME_Freestar != None
        t.AddTextReplacementValue("BountyFS", CRIME_Freestar.GetCrimeGold())
    EndIf
    If CRIME_CrimsonFleet != None
        t.AddTextReplacementValue("BountyCF", CRIME_CrimsonFleet.GetCrimeGold())
    EndIf

    ; Companions
    Int t1 = 100
    Int t2 = 500
    Int t3 = 1000
    If GLOB_AffinityFriendship != None
        t1 = GLOB_AffinityFriendship.GetValue() as Int
    EndIf
    If GLOB_AffinityAffection != None
        t2 = GLOB_AffinityAffection.GetValue() as Int
    EndIf
    If GLOB_AffinityCommitment != None
        t3 = GLOB_AffinityCommitment.GetValue() as Int
    EndIf
    t.AddTextReplacementValue("Thresh1", t1)
    t.AddTextReplacementValue("Thresh2", t2)
    t.AddTextReplacementValue("Thresh3", t3)

    Int ci = 0
    While ci < 4
        Actor comp = GetCompanionByIndex(ci)
        Int aff = 0
        Int lvl = 0
        Int ang = 0
        If comp != None
            If AV_COM_Affinity != None
                aff = comp.GetValue(AV_COM_Affinity) as Int
            EndIf
            If AV_COM_AffinityLevel != None
                lvl = comp.GetValue(AV_COM_AffinityLevel) as Int
            EndIf
            If AV_COM_AngerLevel != None
                ang = comp.GetValue(AV_COM_AngerLevel) as Int
            EndIf
        EndIf
        t.AddTextReplacementValue("CompAff" + ci, aff)

        Message stageTok = SD_Tok_Neutral
        If lvl == 1
            stageTok = SD_Tok_Friend
        ElseIf lvl == 2
            stageTok = SD_Tok_Affection
        ElseIf lvl >= 3
            stageTok = SD_Tok_Commit
        EndIf
        If stageTok != None
            t.AddTextReplacementData("CompStage" + ci, stageTok)
        EndIf

        If ang > 0 && SD_Tok_Angry != None
            t.AddTextReplacementData("CompMood" + ci, SD_Tok_Angry)
        ElseIf SD_Tok_Calm != None
            t.AddTextReplacementData("CompMood" + ci, SD_Tok_Calm)
        EndIf
        ci += 1
    EndWhile

    ; Ship & Crew
    SpaceshipReference[] owned = Game.GetPlayerOwnedShips()
    Int fleetCount = 0
    If owned != None
        fleetCount = owned.Length
    EndIf
    t.AddTextReplacementValue("FleetCount", fleetCount)

    SpaceshipReference home = Game.GetPlayerHomeSpaceShip()
    Bool bSarahCrew = false
    Bool bSamCrew = false
    Bool bBarrettCrew = false
    Bool bAndrejaCrew = false
    Int crewOther = 0
    Int crewCount = 0
    Int crewSlots = 0

    If home != None
        If AV_Health != None
            t.AddTextReplacementValue("ShipHull", home.GetValue(AV_Health) as Int)
            t.AddTextReplacementValue("ShipHullBase", home.GetBaseValue(AV_Health) as Int)
        EndIf
        If AV_ShieldMaxHealth != None
            t.AddTextReplacementValue("ShipShield", home.GetValue(AV_ShieldMaxHealth) as Int)
        EndIf
        If AV_ShipReactorPower != None
            t.AddTextReplacementValue("ShipReactor", home.GetValue(AV_ShipReactorPower) as Int)
        EndIf
        If AV_ShipGravMaxDist != None
            t.AddTextReplacementValue("ShipGrav", home.GetValue(AV_ShipGravMaxDist) as Int)
        EndIf
        t.AddTextReplacementValue("ShipCargoUsed", home.GetWeightInContainer() as Int)
        t.AddTextReplacementValue("ShipCargoMax", home.GetShipMaxCargoWeight() as Int)

        If AV_ShipCrewSlots != None
            crewSlots = home.GetValue(AV_ShipCrewSlots) as Int
        EndIf
        Actor[] crew = home.GetAllCrewMembers()
        If crew != None
            crewCount = crew.Length
            Int k = 0
            While k < crew.Length
                Actor m = crew[k]
                Int mIdx = GetCompanionIndex(m)
                If mIdx == 0
                    bSarahCrew = true
                ElseIf mIdx == 1
                    bSamCrew = true
                ElseIf mIdx == 2
                    bBarrettCrew = true
                ElseIf mIdx == 3
                    bAndrejaCrew = true
                ElseIf m != None
                    crewOther += 1
                EndIf
                k += 1
            EndWhile
        EndIf
    Else
        t.AddTextReplacementValue("ShipHull", 0)
        t.AddTextReplacementValue("ShipHullBase", 0)
        t.AddTextReplacementValue("ShipShield", 0)
        t.AddTextReplacementValue("ShipReactor", 0)
        t.AddTextReplacementValue("ShipGrav", 0)
        t.AddTextReplacementValue("ShipCargoUsed", 0)
        t.AddTextReplacementValue("ShipCargoMax", 0)
    EndIf

    t.AddTextReplacementValue("ShipCrewCount", crewCount)
    t.AddTextReplacementValue("ShipCrewSlots", crewSlots)
    t.AddTextReplacementValue("CrewOtherCount", crewOther)
    SetBoolToken(t, "CrewSarah", bSarahCrew, SD_Tok_OnCrew, SD_Tok_NotCrew)
    SetBoolToken(t, "CrewSam", bSamCrew, SD_Tok_OnCrew, SD_Tok_NotCrew)
    SetBoolToken(t, "CrewBarrett", bBarrettCrew, SD_Tok_OnCrew, SD_Tok_NotCrew)
    SetBoolToken(t, "CrewAndreja", bAndrejaCrew, SD_Tok_OnCrew, SD_Tok_NotCrew)

    ; Career Stats
    t.AddTextReplacementValue("StatSystems", Game.QueryStat("Systems Visited"))
    t.AddTextReplacementValue("StatPlanets", Game.QueryStat("Planets Landed On"))
    t.AddTextReplacementValue("StatSideQuests", Game.QueryStat("Side Quests Completed"))
    t.AddTextReplacementValue("StatActivities", Game.QueryStat("Activities Completed"))
    t.AddTextReplacementValue("StatLocks", Game.QueryStat("Locks Picked"))
    t.AddTextReplacementValue("StatWeapons", Game.QueryStat("Weapons Improved"))
    t.AddTextReplacementValue("StatPeople", Game.QueryStat("People Killed"))
    t.AddTextReplacementValue("StatCreatures", Game.QueryStat("Creatures Killed"))
    t.AddTextReplacementValue("StatInorg", Game.QueryStat("Inorganic Resources Gathered"))
    t.AddTextReplacementValue("StatOrg", Game.QueryStat("Organic Resources Gathered"))

    ; Cross-Mod Empire & Exchange Summary (zero hard dependency)
    Int empSites = 0
    Int empGrowth = 0
    If Game.IsPluginInstalled("FrontierRestoration.esm")
        GlobalVariable gSites = Game.GetFormFromFile(0x000906, "FrontierRestoration.esm") as GlobalVariable
        GlobalVariable gGrow = Game.GetFormFromFile(0x000908, "FrontierRestoration.esm") as GlobalVariable
        If gSites != None
            empSites = gSites.GetValueInt()
        EndIf
        If gGrow != None
            empGrowth = gGrow.GetValueInt()
        EndIf
    EndIf
    t.AddTextReplacementValue("EmpSites", empSites)
    t.AddTextReplacementValue("EmpGrowth", empGrowth)

    Int exRankLv = 0
    Int exProfit = 0
    Int exTrades = 0
    Int exContracts = 0
    Int exGuildOp = 0
    If Game.IsPluginInstalled("StarfieldExchange.esm")
        GlobalVariable gRank = Game.GetFormFromFile(0x000890, "StarfieldExchange.esm") as GlobalVariable
        GlobalVariable gProf = Game.GetFormFromFile(0x000891, "StarfieldExchange.esm") as GlobalVariable
        GlobalVariable gTrades = Game.GetFormFromFile(0x000892, "StarfieldExchange.esm") as GlobalVariable
        GlobalVariable gCon = Game.GetFormFromFile(0x000893, "StarfieldExchange.esm") as GlobalVariable
        GlobalVariable gGuild = Game.GetFormFromFile(0x0008A5, "StarfieldExchange.esm") as GlobalVariable
        If gRank != None
            exRankLv = gRank.GetValueInt() + 1
        EndIf
        If gProf != None
            exProfit = gProf.GetValueInt()
        EndIf
        If gTrades != None
            exTrades = gTrades.GetValueInt()
        EndIf
        If gCon != None
            exContracts = gCon.GetValueInt()
        EndIf
        If gGuild != None
            exGuildOp = gGuild.GetValueInt()
        EndIf
    EndIf
    t.AddTextReplacementValue("ExRankLv", exRankLv)
    t.AddTextReplacementValue("ExProfit", exProfit)
    t.AddTextReplacementValue("ExTrades", exTrades)
    t.AddTextReplacementValue("ExContracts", exContracts)
    t.AddTextReplacementValue("ExGuildOp", exGuildOp)
EndFunction

Bool Function HasVanillaQuestDone(Int aiFormID)
    Quest q = Game.GetFormFromFile(aiFormID, "Starfield.esm") as Quest
    Return (q != None && q.IsCompleted())
EndFunction

Bool Function HasVanillaPerk(Actor p, Int aiFormID)
    Perk pk = Game.GetFormFromFile(aiFormID, "Starfield.esm") as Perk
    Return (pk != None && p.HasPerk(pk))
EndFunction

Bool Function WearsVanillaKw(Actor p, Int aiFormID)
    Keyword kw = Game.GetFormFromFile(aiFormID, "Starfield.esm") as Keyword
    Return (kw != None && p.WornHasKeyword(kw))
EndFunction

Bool Function WearsVanillaForm(Actor p, Int aiFormID)
    Form f = Game.GetFormFromFile(aiFormID, "Starfield.esm")
    Return (f != None && p.IsEquipped(f))
EndFunction

Function SetTokSafe(ObjectReference t, String asKey, Message akMsg)
    If t != None && akMsg != None
        t.AddTextReplacementData(asKey, akMsg)
    EndIf
EndFunction

Function PopulateTitleAndUniformTokens(ObjectReference t, Actor p, Int aiNGPlus)
    If t == None || p == None
        Return
    EndIf

    ; --- 1. Check earned faction / quest / cross-mod titles ---
    Bool isConst = (FAC_Constellation != None && p.GetFactionRank(FAC_Constellation) >= 0)
    Bool isVanguard = (FAC_UCVanguard != None && p.GetFactionRank(FAC_UCVanguard) >= 0) || (FAC_PlayerVanguard != None && p.GetFactionRank(FAC_PlayerVanguard) >= 0) || (PERK_UCVanguard != None && p.HasPerk(PERK_UCVanguard))
    Bool isCitizen1 = HasVanillaPerk(p, 0x00219A56)
    Bool isClassOne = HasVanillaPerk(p, 0x002119C1) || HasVanillaQuestDone(0x001FC858) ; UC09
    Bool isSysDef = (FAC_UCSysDef != None && p.GetFactionRank(FAC_UCSysDef) >= 0) || (PERK_UCSysDef != None && p.HasPerk(PERK_UCSysDef))
    Bool isRangerMember = (FAC_FreestarRangers != None && p.GetFactionRank(FAC_FreestarRangers) >= 0) || HasVanillaQuestDone(0x002944B8) ; FC02
    Bool isFullRanger = HasVanillaQuestDone(0x001A54F9) ; FC09
    Bool isRyujin = (FAC_Ryujin != None && p.GetFactionRank(FAC_Ryujin) >= 0) || (PERK_Ryujin != None && p.HasPerk(PERK_Ryujin))
    Bool isRyujinSr = HasVanillaQuestDone(0x0018B717) ; RI08
    Bool isFleet = (PERK_CrimsonFleet != None && p.HasPerk(PERK_CrimsonFleet))
    Bool isMantis = HasVanillaQuestDone(0x001CD001) ; MS04
    Bool isStarborn = (PERK_Starborn != None && p.HasPerk(PERK_Starborn)) || aiNGPlus >= 1
    Bool isGuildMaster = false
    If Game.IsPluginInstalled("StarfieldExchange.esm")
        GlobalVariable gGuild = Game.GetFormFromFile(0x0008A5, "StarfieldExchange.esm") as GlobalVariable
        If gGuild != None && gGuild.GetValueInt() >= 5
            isGuildMaster = true
        EndIf
    EndIf

    Message ucTitle = SD_Tok_TitleNone
    If isClassOne
        ucTitle = SD_Tok_TitleClassOne
    ElseIf isCitizen1
        ucTitle = SD_Tok_TitleCitizen1
    ElseIf isVanguard
        ucTitle = SD_Tok_TitleVanguard
    ElseIf isSysDef
        ucTitle = SD_Tok_TitleSysDef
    EndIf

    Message fcTitle = SD_Tok_TitleNone
    If isFullRanger
        fcTitle = SD_Tok_TitleRanger
    ElseIf isRangerMember
        fcTitle = SD_Tok_TitleDeputy
    EndIf

    Message riTitle = SD_Tok_TitleNone
    If isRyujinSr
        riTitle = SD_Tok_TitleRyujinSr
    ElseIf isRyujin
        riTitle = SD_Tok_TitleRyujin
    EndIf

    Message constTitle = SD_Tok_TitleNone
    If isConst
        constTitle = SD_Tok_TitleConst
    EndIf

    Message specialTitle = SD_Tok_TitleNone
    If isStarborn
        specialTitle = SD_Tok_TitleStarborn
    ElseIf isGuildMaster
        specialTitle = SD_Tok_TitleGuildMaster
    ElseIf isMantis
        specialTitle = SD_Tok_TitleMantis
    ElseIf isFleet
        specialTitle = SD_Tok_TitleFleet
    ElseIf isSysDef
        specialTitle = SD_Tok_TitleSysDef
    EndIf

    ; --- 2. Detect currently worn uniform / spacesuit regalia ---
    ; 0=Civilian, 1=Ranger, 2=Vanguard/UC, 3=SysDef, 4=Constellation, 5=Ryujin, 6=Fleet, 7=Mantis, 8=Starborn
    Int wornCode = 0
    If WearsVanillaKw(p, 0x0003B685) || WearsVanillaKw(p, 0x0030C1C4) || WearsVanillaForm(p, 0x00224FE9) || WearsVanillaForm(p, 0x0022856C) || WearsVanillaForm(p, 0x0013730B) || WearsVanillaForm(p, 0x00227CA0)
        wornCode = 1 ; Freestar Ranger
    ElseIf WearsVanillaKw(p, 0x000F4C08) || WearsVanillaForm(p, 0x0021C1FB) || WearsVanillaForm(p, 0x003329B4) || WearsVanillaForm(p, 0x003329BB) || WearsVanillaForm(p, 0x00398103) || WearsVanillaForm(p, 0x00398104)
        wornCode = 3 ; UC SysDef
    ElseIf WearsVanillaKw(p, 0x00248C17) || WearsVanillaKw(p, 0x0030C1F2) || WearsVanillaKw(p, 0x0030C1E1) || WearsVanillaKw(p, 0x0030C1DD) || WearsVanillaKw(p, 0x0030C1E4) || WearsVanillaForm(p, 0x003CAF7E) || WearsVanillaForm(p, 0x002C6E7F)
        wornCode = 2 ; UC Vanguard / Military
    ElseIf WearsVanillaKw(p, 0x0030C1BE)
        wornCode = 7 ; Mantis
    ElseIf WearsVanillaKw(p, 0x0030C1D1) || WearsVanillaForm(p, 0x0012E187)
        wornCode = 8 ; Starborn
    ElseIf WearsVanillaKw(p, 0x00157D42) || WearsVanillaKw(p, 0x0030C1B5) || WearsVanillaForm(p, 0x0001754D) || WearsVanillaForm(p, 0x001E2B18)
        wornCode = 4 ; Constellation
    ElseIf WearsVanillaKw(p, 0x002BA8A7) || WearsVanillaKw(p, 0x002871C4) || WearsVanillaForm(p, 0x001A52D1) || WearsVanillaForm(p, 0x002265B0)
        wornCode = 5 ; Ryujin Corporate
    ElseIf WearsVanillaKw(p, 0x0030C19F) || WearsVanillaKw(p, 0x0030C1A5) || WearsVanillaKw(p, 0x0030C1A2) || WearsVanillaKw(p, 0x0030C1A7) || WearsVanillaForm(p, 0x0022766B) || WearsVanillaForm(p, 0x0004B977)
        wornCode = 6 ; Crimson Fleet
    EndIf

    Message uniTok = SD_Tok_UniCivilian
    Message matchTok = SD_Tok_UniMatchNo
    Message mainTitle = SD_Tok_TitleIndep

    If wornCode == 1
        uniTok = SD_Tok_UniRanger
        If isFullRanger || isRangerMember
            matchTok = SD_Tok_UniMatchYes
            mainTitle = fcTitle
        Else
            matchTok = SD_Tok_UniDisguise
        EndIf
    ElseIf wornCode == 2
        uniTok = SD_Tok_UniVanguard
        If isClassOne || isCitizen1 || isVanguard
            matchTok = SD_Tok_UniMatchYes
            mainTitle = ucTitle
        Else
            matchTok = SD_Tok_UniDisguise
        EndIf
    ElseIf wornCode == 3
        uniTok = SD_Tok_UniSysDef
        If isSysDef
            matchTok = SD_Tok_UniMatchYes
            mainTitle = SD_Tok_TitleSysDef
        Else
            matchTok = SD_Tok_UniDisguise
        EndIf
    ElseIf wornCode == 4
        uniTok = SD_Tok_UniConst
        If isConst
            matchTok = SD_Tok_UniMatchYes
            mainTitle = SD_Tok_TitleConst
        Else
            matchTok = SD_Tok_UniDisguise
        EndIf
    ElseIf wornCode == 5
        uniTok = SD_Tok_UniRyujin
        If isRyujinSr || isRyujin
            matchTok = SD_Tok_UniMatchYes
            mainTitle = riTitle
        Else
            matchTok = SD_Tok_UniDisguise
        EndIf
    ElseIf wornCode == 6
        uniTok = SD_Tok_UniFleet
        If isFleet
            matchTok = SD_Tok_UniMatchYes
            mainTitle = SD_Tok_TitleFleet
        Else
            matchTok = SD_Tok_UniDisguise
        EndIf
    ElseIf wornCode == 7
        uniTok = SD_Tok_UniMantis
        If isMantis
            matchTok = SD_Tok_UniMatchYes
            mainTitle = SD_Tok_TitleMantis
        Else
            matchTok = SD_Tok_UniDisguise
        EndIf
    ElseIf wornCode == 8
        uniTok = SD_Tok_UniStarborn
        If isStarborn
            matchTok = SD_Tok_UniMatchYes
            mainTitle = SD_Tok_TitleStarborn
        Else
            matchTok = SD_Tok_UniDisguise
        EndIf
    EndIf

    ; If not in a matching faction uniform, pick highest earned title as headline
    If mainTitle == SD_Tok_TitleIndep
        If isClassOne
            mainTitle = SD_Tok_TitleClassOne
        ElseIf isFullRanger
            mainTitle = SD_Tok_TitleRanger
        ElseIf isStarborn
            mainTitle = SD_Tok_TitleStarborn
        ElseIf isGuildMaster
            mainTitle = SD_Tok_TitleGuildMaster
        ElseIf isRyujinSr
            mainTitle = SD_Tok_TitleRyujinSr
        ElseIf isCitizen1
            mainTitle = SD_Tok_TitleCitizen1
        ElseIf isVanguard
            mainTitle = SD_Tok_TitleVanguard
        ElseIf isRangerMember
            mainTitle = SD_Tok_TitleDeputy
        ElseIf isSysDef
            mainTitle = SD_Tok_TitleSysDef
        ElseIf isRyujin
            mainTitle = SD_Tok_TitleRyujin
        ElseIf isFleet
            mainTitle = SD_Tok_TitleFleet
        ElseIf isMantis
            mainTitle = SD_Tok_TitleMantis
        ElseIf isConst
            mainTitle = SD_Tok_TitleConst
        EndIf
    EndIf

    SetTokSafe(t, "MainTitleTok", mainTitle)
    SetTokSafe(t, "UniformTok", uniTok)
    SetTokSafe(t, "UniformMatchTok", matchTok)
    SetTokSafe(t, "TitleUC", ucTitle)
    SetTokSafe(t, "TitleFC", fcTitle)
    SetTokSafe(t, "TitleRI", riTitle)
    SetTokSafe(t, "TitleConst", constTitle)
    SetTokSafe(t, "TitleSpecial", specialTitle)
EndFunction

Function SetFactionStatusToken(ObjectReference t, Actor p, String asToken, Faction akFac, Perk akPerk)
    Int rank = -1
    If akFac != None
        rank = p.GetFactionRank(akFac)
    EndIf
    Bool hasPerk = (akPerk != None && p.HasPerk(akPerk))

    If rank >= 0 && SD_Tok_Member != None
        t.AddTextReplacementData(asToken, SD_Tok_Member)
    ElseIf hasPerk && SD_Tok_Allied != None
        t.AddTextReplacementData(asToken, SD_Tok_Allied)
    ElseIf SD_Tok_Outsider != None
        t.AddTextReplacementData(asToken, SD_Tok_Outsider)
    EndIf
EndFunction

Function SetBoolToken(ObjectReference t, String asToken, Bool abFlag, Message akTrueTok, Message akFalseTok)
    If abFlag && akTrueTok != None
        t.AddTextReplacementData(asToken, akTrueTok)
    ElseIf akFalseTok != None
        t.AddTextReplacementData(asToken, akFalseTok)
    EndIf
EndFunction

Function OpenSettingsMenu()
    If SD_Msg_Settings == None
        Return
    EndIf

    While true
        Int c = SD_Msg_Settings.Show()
        If c == 0
            bShowFullMagChecklist = !bShowFullMagChecklist
            If bShowFullMagChecklist
                Debug.Notification("Dossier Magazines: FULL CHECKLIST (showing 0/X uncollected series).")
            Else
                Debug.Notification("Dossier Magazines: ACTIVE ONLY (hiding uncollected series).")
            EndIf
        ElseIf c == 1
            bAffinityAlertsDisabled = !bAffinityAlertsDisabled
            If bAffinityAlertsDisabled
                Debug.Notification("Dossier Affinity Alerts: OFF.")
            Else
                Debug.Notification("Dossier Affinity Alerts: ON.")
            EndIf
        ElseIf c == 2
            bUseClassicPopup = false
            Debug.Notification("Switched to Full-Screen Terminal OS Mode. Reopen Personal Dossier Slate.")
            Return
        Else
            Return
        EndIf
    EndWhile
EndFunction

; ============================================================================
; Page 1: Core Stats & Resistances
; ============================================================================

Function ShowCoreStatsReport(Actor p)
    Int credits = 0
    If Credits001 != None
        credits = p.GetItemCount(Credits001)
    EndIf

    Int ng = 0
    If AV_UnityCount != None
        ng = p.GetValue(AV_UnityCount) as Int
    EndIf

    String s = "CORE STATS & RESISTANCES\n"
    s += "Level: " + p.GetLevel() + " | NG+: " + ng + " | Credits: " + credits + "\n\n"

    s += "Vitals & Mobility:\n"
    If AV_Health != None
        s += "- Health: " + (p.GetValue(AV_Health) as Int) + " / " + (p.GetBaseValue(AV_Health) as Int) + " base\n"
    EndIf
    If AV_Oxygen != None
        s += "- Oxygen: " + (p.GetValue(AV_Oxygen) as Int) + " / " + (p.GetBaseValue(AV_Oxygen) as Int) + " base\n"
    EndIf
    If AV_CarryWeight != None
        s += "- Carry Weight: " + (p.GetWeightInContainer() as Int) + " / " + (p.GetValue(AV_CarryWeight) as Int) + " kg (base " + (p.GetBaseValue(AV_CarryWeight) as Int) + ")\n"
    EndIf
    If AV_SpeedMult != None
        s += "- Move Speed: " + (p.GetValue(AV_SpeedMult) as Int) + "%\n"
    EndIf

    s += "\nCombat Resistances:\n"
    If AV_DamageResist != None
        s += "- Physical: " + (p.GetValue(AV_DamageResist) as Int) + " | "
    EndIf
    If AV_EnergyResist != None
        s += "Energy: " + (p.GetValue(AV_EnergyResist) as Int) + " | "
    EndIf
    If AV_EMResist != None
        s += "EM: " + (p.GetValue(AV_EMResist) as Int)
    EndIf
    s += "\n"

    s += "\nEnvironmental Resistances:\n"
    If AV_EnvThermal != None
        s += "- Thermal: " + (p.GetValue(AV_EnvThermal) as Int) + " | "
    EndIf
    If AV_EnvCorrosive != None
        s += "Corrosive: " + (p.GetValue(AV_EnvCorrosive) as Int) + "\n"
    EndIf
    If AV_EnvAirborne != None
        s += "- Airborne: " + (p.GetValue(AV_EnvAirborne) as Int) + " | "
    EndIf
    If AV_EnvRadiation != None
        s += "Radiation: " + (p.GetValue(AV_EnvRadiation) as Int) + "\n"
    EndIf

    s += "\nModifiers:\n"
    If AV_PersuasionMult != None
        s += "- Persuasion Mult: " + FormatPct(p.GetValue(AV_PersuasionMult)) + "\n"
    EndIf
    If AV_XPBonusMult != None
        s += "- XP Bonus Mult: " + FormatPct(p.GetValue(AV_XPBonusMult)) + "\n"
    EndIf
    If AV_SneakAttackMult != None
        s += "- Sneak Attack Mult: " + FormatMult(p.GetValue(AV_SneakAttackMult)) + "\n"
    EndIf
    If AV_OxygenUseMult != None
        s += "- O2 Drain Mult: " + FormatPct(p.GetValue(AV_OxygenUseMult)) + "\n"
    EndIf

    Debug.MessageBox(s)
EndFunction

String Function FormatPct(Float afVal)
    Int pct = (afVal * 100.0) as Int
    Return pct + "%"
EndFunction

String Function FormatMult(Float afVal)
    Int tenths = (afVal * 10.0) as Int
    Int whole = tenths / 10
    Int frac = tenths - (whole * 10)
    If frac < 0
        frac = -frac
    EndIf
    Return whole + "." + frac + "x"
EndFunction

; ============================================================================
; Page 2: Permanent Effects & Skill Magazines
; ============================================================================

Function ShowPermanentEffectsReport(Actor p)
    Int totalMags = Game.QueryStat("Magazines Found")
    String modeLabel = "Active Only"
    If bShowFullMagChecklist
        modeLabel = "Full Checklist"
    EndIf

    String s = "PERMANENT EFFECTS & MAGAZINES (" + modeLabel + ")\n"
    s += "Total Magazines Found: " + totalMags + "\n\n"

    ; Active Traits
    String traitText = ""
    Int traitCount = 0
    If TraitPerks != None
        Int t = 0
        While t < TraitPerks.Length
            If TraitPerks[t] != None && p.HasPerk(TraitPerks[t])
                traitText += "- " + GetTraitSummary(t) + "\n"
                traitCount += 1
            EndIf
            t += 1
        EndWhile
    EndIf

    s += "Active Traits (" + traitCount + "):\n"
    If traitCount == 0
        s += "- None\n"
    Else
        s += traitText
    EndIf

    ; Multi-issue Skill Magazines (exact X/Y count from distinct FormIDs)
    s += "\nMulti-Issue Magazines:\n"
    Int mCount = 0
    mCount += AppendMultiMagLine(p, MagEnhancePerks, "Enhance Your Life", 5, "Med pack / Food / HP bonus")
    String multiBuf = ""
    multiBuf += FormatMultiMagEntry(p, MagEnhancePerks, "Enhance Your Life", 5, "HP & Heal bonus")
    multiBuf += FormatMultiMagEntry(p, MagNeonPerks, "Neon Nights", 5, "Chem/Vendor/Resist bonus")
    multiBuf += FormatMultiMagEntry(p, MagNewAtlantisPerks, "The New Atlantian", 5, "Food & O2 bonus")
    multiBuf += FormatMultiMagEntry(p, MagNasaPerks, "NASA Colonization", 10, "Ship/Outpost/Fuel bonus")
    multiBuf += FormatMultiMagEntry(p, MagStarshipPerks, "Exp. Starship Schematics", 10, "Ship system bonus")
    If multiBuf == ""
        s += "- None collected yet\n"
    Else
        s += multiBuf
    EndIf

    ; Multi-rank Single-FormID Magazine Series
    String singleBuf = ""
    If SingleMagPerks != None
        Int i = 0
        While i < SingleMagPerks.Length
            Bool hasIt = (SingleMagPerks[i] != None && p.HasPerk(SingleMagPerks[i]))
            If hasIt
                singleBuf += "- [ON] " + GetSingleMagSummary(i) + "\n"
            ElseIf bShowFullMagChecklist
                singleBuf += "- [  ] " + GetSingleMagSummary(i) + "\n"
            EndIf
            i += 1
        EndWhile
    EndIf

    s += "\nMagazine Series (Perk Active):\n"
    If singleBuf == ""
        s += "- None collected yet\n"
    Else
        s += singleBuf
    EndIf

    If !bShowFullMagChecklist
        s += "\n(Switch to Full Checklist in Settings to see missing series.)"
    EndIf

    Debug.MessageBox(s)
EndFunction

Int Function AppendMultiMagLine(Actor p, Perk[] arr, String asName, Int aiMax, String asBonus)
    If arr == None
        Return 0
    EndIf
    Int c = 0
    Int i = 0
    While i < arr.Length
        If arr[i] != None && p.HasPerk(arr[i])
            c += 1
        EndIf
        i += 1
    EndWhile
    Return c
EndFunction

String Function FormatMultiMagEntry(Actor p, Perk[] arr, String asName, Int aiMax, String asBonus)
    Int c = AppendMultiMagLine(p, arr, asName, aiMax, asBonus)
    If c > 0 || bShowFullMagChecklist
        Return "- " + asName + ": " + c + "/" + aiMax + " (" + asBonus + ")\n"
    EndIf
    Return ""
EndFunction

String Function GetTraitSummary(Int aiIdx)
    If aiIdx == 0
        Return "Serpent's Embrace (Grav jump +25 HP/O2)"
    ElseIf aiIdx == 1
        Return "Raised Universal"
    ElseIf aiIdx == 2
        Return "Raised Enlightened"
    ElseIf aiIdx == 3
        Return "Neon Street Rat"
    ElseIf aiIdx == 4
        Return "UC Native"
    ElseIf aiIdx == 5
        Return "Freestar Collective Settler"
    ElseIf aiIdx == 6
        Return "Empath (Companion mood buff/debuff)"
    ElseIf aiIdx == 7
        Return "Extrovert (Less O2 w/ companions)"
    ElseIf aiIdx == 8
        Return "Introvert (Less O2 solo)"
    ElseIf aiIdx == 9
        Return "Hero Worshipped (Adoring Fan)"
    ElseIf aiIdx == 10
        Return "Alien DNA (+50 HP/O2, weaker food/meds)"
    ElseIf aiIdx == 11
        Return "Wanted (Low-HP dmg boost, bounty hunters)"
    ElseIf aiIdx == 12
        Return "Kid Stuff (Parents, 2% credits/wk)"
    ElseIf aiIdx == 13
        Return "Dream Home (Nesoi house & mortgage)"
    ElseIf aiIdx == 14
        Return "Taskmaster (Self-repairing crewed ship)"
    ElseIf aiIdx == 15
        Return "Terra Firma (+50 HP/O2 on ground)"
    ElseIf aiIdx == 16
        Return "Spaced (+50 HP/O2 in space)"
    EndIf
    Return "Trait #" + aiIdx
EndFunction

String Function GetSingleMagSummary(Int aiIdx)
    If aiIdx == 0
        Return "Peak Performance (+5 kg Carry Wt/issue)"
    ElseIf aiIdx == 1
        Return "CombaTech Catalog (Range/Acc +5%)"
    ElseIf aiIdx == 2
        Return "Constellation Guide (Fall dmg -5%)"
    ElseIf aiIdx == 3
        Return "Cyber Runner's Cipher (+Stealth/Hacking)"
    ElseIf aiIdx == 4
        Return "Freestar Captain's Log (Ship cargo/fuel)"
    ElseIf aiIdx == 5
        Return "Gunslinger's Guide (+5% draw/reload)"
    ElseIf aiIdx == 6
        Return "GRUNT (+5% ballistic dmg & crit)"
    ElseIf aiIdx == 7
        Return "Kryx's Journal (Vendor prices/dmg)"
    ElseIf aiIdx == 8
        Return "Mining Monthly (+5% tool/cutter dmg)"
    ElseIf aiIdx == 9
        Return "Nova Galactic Manual (-1% grav fuel)"
    ElseIf aiIdx == 10
        Return "Va'ruun Scripture (+1% sneak dmg)"
    ElseIf aiIdx == 11
        Return "Solomon's Adventures (+5% night dmg)"
    ElseIf aiIdx == 12
        Return "Tracker's Primer (+5% EM dmg)"
    ElseIf aiIdx == 13
        Return "UC Defense Manual (+5% mag/reload)"
    ElseIf aiIdx == 14
        Return "UC Navigator Chart (-1% jump fuel)"
    ElseIf aiIdx == 15
        Return "Vanguard Space Tactics (+5% shield/wpn)"
    EndIf
    Return "Magazine #" + aiIdx
EndFunction

; ============================================================================
; Page 3: Faction Standing & Bounties
; ============================================================================

Function ShowFactionStandingReport(Actor p)
    String s = "FACTION STANDING & BOUNTIES\n\n"

    s += FormatFactionLine(p, "Constellation", FAC_Constellation, None, None)
    s += FormatFactionLine(p, "United Colonies", None, PERK_UC, CRIME_UC)
    s += FormatFactionLine(p, "UC Vanguard", FAC_PlayerVanguard, PERK_UCVanguard, None)
    s += FormatFactionLine(p, "UC SysDef", FAC_UCSysDef, PERK_UCSysDef, None)
    s += FormatFactionLine(p, "Freestar Collective", FAC_Freestar, PERK_Freestar, CRIME_Freestar)
    s += FormatFactionLine(p, "Freestar Rangers", FAC_FreestarRangers, None, None)
    s += FormatFactionLine(p, "Crimson Fleet", None, PERK_CrimsonFleet, CRIME_CrimsonFleet)
    s += FormatFactionLine(p, "Ryujin Industries", FAC_Ryujin, PERK_Ryujin, None)
    s += FormatFactionLine(p, "House Va'ruun", FAC_Varuun, None, None)
    s += FormatFactionLine(p, "Starborn", None, PERK_Starborn, None)

    Debug.MessageBox(s)
EndFunction

String Function FormatFactionLine(Actor p, String asName, Faction akFac, Perk akPerk, Faction akCrimeFac)
    String status = "Neutral / Outsider"
    Bool hasPerk = (akPerk != None && p.HasPerk(akPerk))
    Int rank = -1
    If akFac != None
        rank = p.GetFactionRank(akFac)
    EndIf

    If rank >= 0
        status = "Member (Rank " + rank + ")"
    ElseIf hasPerk
        status = "Member / Allied"
    EndIf

    String bountyStr = ""
    If akCrimeFac != None
        Int gold = akCrimeFac.GetCrimeGold()
        If gold > 0
            bountyStr = " | BOUNTY: " + gold + " cr"
        Else
            bountyStr = " | Clean"
        EndIf
    EndIf

    Return "- " + asName + ": " + status + bountyStr + "\n"
EndFunction

; ============================================================================
; Page 4: Companion Affinity & Status
; ============================================================================

Function ShowCompanionAffinityReport()
    String alerts = "ON"
    If bAffinityAlertsDisabled
        alerts = "OFF"
    EndIf

    String s = "COMPANION AFFINITY (Live Alerts: " + alerts + ")\n\n"
    s += FormatCompanionLine(0)
    s += FormatCompanionLine(1)
    s += FormatCompanionLine(2)
    s += FormatCompanionLine(3)

    Float t1 = 100.0
    Float t2 = 500.0
    Float t3 = 1000.0
    If GLOB_AffinityFriendship != None
        t1 = GLOB_AffinityFriendship.GetValue()
    EndIf
    If GLOB_AffinityAffection != None
        t2 = GLOB_AffinityAffection.GetValue()
    EndIf
    If GLOB_AffinityCommitment != None
        t3 = GLOB_AffinityCommitment.GetValue()
    EndIf

    s += "\nMilestones: Friend " + (t1 as Int) + " | Affection " + (t2 as Int) + " | Commit " + (t3 as Int)
    Debug.MessageBox(s)
EndFunction

String Function FormatCompanionLine(Int aiIdx)
    Actor c = GetCompanionByIndex(aiIdx)
    String cName = GetCompanionNameByIndex(aiIdx)
    If c == None
        Return "- " + cName + ": Unavailable\n"
    EndIf

    Int aff = 0
    If AV_COM_Affinity != None
        aff = c.GetValue(AV_COM_Affinity) as Int
    EndIf

    Int lvl = 0
    If AV_COM_AffinityLevel != None
        lvl = c.GetValue(AV_COM_AffinityLevel) as Int
    EndIf

    String stage = "Neutral"
    If lvl == 1
        stage = "Friendship"
    ElseIf lvl == 2
        stage = "Affection"
    ElseIf lvl >= 3
        stage = "Commitment"
    EndIf

    Int anger = 0
    If AV_COM_AngerLevel != None
        anger = c.GetValue(AV_COM_AngerLevel) as Int
    EndIf

    String mood = "Calm"
    If anger > 0
        mood = "ANGRY (Lv " + anger + ")"
    EndIf

    Return "- " + cName + ": " + aff + GetNextMilestoneText(aff as Float) + "\n  Stage: " + stage + " | Mood: " + mood + "\n"
EndFunction

; ============================================================================
; Page 5: Ship & Crew Summary
; ============================================================================

Function ShowShipAndCrewReport()
    String s = "SHIP & CREW SUMMARY\n\n"

    SpaceshipReference[] owned = Game.GetPlayerOwnedShips()
    Int fleetCount = 0
    If owned != None
        fleetCount = owned.Length
    EndIf
    s += "Owned Ships in Fleet: " + fleetCount + "\n"

    SpaceshipReference home = Game.GetPlayerHomeSpaceShip()
    If home == None
        s += "\nNo active home ship detected."
        Debug.MessageBox(s)
        Return
    EndIf

    s += "\nActive Home Ship:\n"
    If AV_Health != None
        s += "- Hull: " + (home.GetValue(AV_Health) as Int) + " / " + (home.GetBaseValue(AV_Health) as Int) + "\n"
    EndIf
    If AV_ShieldMaxHealth != None
        s += "- Max Shield: " + (home.GetValue(AV_ShieldMaxHealth) as Int) + "\n"
    EndIf
    If AV_ShipReactorPower != None
        s += "- Reactor Power: " + (home.GetValue(AV_ShipReactorPower) as Int) + "\n"
    EndIf
    If AV_ShipGravMaxDist != None
        s += "- Grav Jump Range: " + (home.GetValue(AV_ShipGravMaxDist) as Int) + " ly\n"
    EndIf
    s += "- Cargo: " + (home.GetWeightInContainer() as Int) + " / " + (home.GetShipMaxCargoWeight() as Int) + " kg\n"

    Int slots = 0
    If AV_ShipCrewSlots != None
        slots = home.GetValue(AV_ShipCrewSlots) as Int
    EndIf

    Actor[] crew = home.GetAllCrewMembers()
    Int crewCount = 0
    If crew != None
        crewCount = crew.Length
    EndIf

    s += "\nAssigned Crew: " + crewCount
    If slots > 0
        s += " / " + slots + " slots"
    EndIf
    s += "\n"

    If crewCount == 0
        s += "- None assigned\n"
    Else
        Int otherCount = 0
        Int i = 0
        While i < crew.Length
            Actor m = crew[i]
            Int ci = GetCompanionIndex(m)
            If ci >= 0
                s += "- " + GetCompanionNameByIndex(ci) + "\n"
            ElseIf m != None
                otherCount += 1
            EndIf
            i += 1
        EndWhile
        If otherCount > 0
            s += "- Plus " + otherCount + " other assigned crew member(s)\n"
        EndIf
    EndIf

    Debug.MessageBox(s)
EndFunction

; ============================================================================
; Page 6: Career & Economy Snapshot
; ============================================================================

Function ShowCareerSnapshotReport(Actor p)
    Int credits = 0
    If Credits001 != None
        credits = p.GetItemCount(Credits001)
    EndIf

    String s = "CAREER & ECONOMY SNAPSHOT\n"
    s += "Credits on Hand: " + credits + "\n\n"

    s += "Exploration:\n"
    s += "- Systems Visited: " + Game.QueryStat("Systems Visited") + "\n"
    s += "- Planets Landed On: " + Game.QueryStat("Planets Landed On") + "\n"
    s += "- Magazines Found: " + Game.QueryStat("Magazines Found") + "\n\n"

    s += "Quests & Skills:\n"
    s += "- Side Quests Completed: " + Game.QueryStat("Side Quests Completed") + "\n"
    s += "- Activities Completed: " + Game.QueryStat("Activities Completed") + "\n"
    s += "- Locks Picked: " + Game.QueryStat("Locks Picked") + "\n"
    s += "- Weapons Improved: " + Game.QueryStat("Weapons Improved") + "\n\n"

    s += "Combat & Gathering:\n"
    s += "- People Killed: " + Game.QueryStat("People Killed") + "\n"
    s += "- Creatures Killed: " + Game.QueryStat("Creatures Killed") + "\n"
    s += "- Inorganic Gathered: " + Game.QueryStat("Inorganic Resources Gathered") + "\n"
    s += "- Organic Gathered: " + Game.QueryStat("Organic Resources Gathered") + "\n"

    Debug.MessageBox(s)
EndFunction
