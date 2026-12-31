import flash.display.Bitmap;
import flash.display.BitmapData;
import flash.display.Graphics;
import flash.display.PixelSnapping;
import flash.display.Sprite;
import flash.events.Event;
import flash.text.AntiAliasType;
import flash.text.TextField;
import flash.text.TextFormat;
import flash.text.TextFormatAlign;

@:keep class ExchangeThumb_0  extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_1  extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_2  extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_3  extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_4  extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_5  extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_6  extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_7  extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_8  extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_9  extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_10 extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_11 extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_12 extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_13 extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_14 extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_15 extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_16 extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_17 extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_18 extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }
@:keep class ExchangeThumb_19 extends BitmapData { public function new(w:Int = 576, h:Int = 256) super(w, h); }

@:keep
class ExchangeTradeCard {
    static inline var CARD_NAME:String = "seTacticalCard";
    static inline var WATCHER_NAME:String = "seCardWatcher";
    static inline var CARD_X:Float = 64.0;
    static inline var CARD_Y:Float = 166.0;
    static inline var CARD_W:Float = 684.0;
    static inline var CARD_H:Float = 716.0;

    static var initialized:Bool;
    static var thumbCache:Array<BitmapData>;
    static var lastGoodIdx:Int;
    static var lastSeenSelIdx:Int;
    static var activeMode:Int; // 0=none, 1=commodityList, 2=orderDesk, 3=bestRoutes, 4=contracts
    static var activeView:Dynamic;
    static var activeData:Dynamic;
    static var cachedFont:String;

    static var NAMES:Array<String>;
    static var MATCH_KEYS:Array<String>;
    static var MASSES:Array<String>;
    static var UNIT_KG:Array<Float>;
    static var BASE_PRICES:Array<Int>;
    static var LORE:Array<String>;
    static var BEST_BUY:Array<String>;
    static var TOP_SELL:Array<String>;
    static var HUB_SYSTEMS:Array<String>;
    static var HUB_LOCATIONS:Array<String>;
    static var HUB_PLANETS:Array<String>;

    public static function main():Void {
    }

    static function ensureInit():Void {
        if (initialized) return;
        initialized = true;
        lastGoodIdx = 0;
        lastSeenSelIdx = -999;
        activeMode = 0;
        cachedFont = "$NB_Grotesk_Semibold";
        thumbCache = [
            null, null, null, null, null, null, null, null, null, null,
            null, null, null, null, null, null, null, null, null, null
        ];
        NAMES = [
            "Bio-MedTech Pallet",
            "Luxury Consumer Crate",
            "Refined Ore Pallet",
            "Heavy Mining Alloys",
            "Agri-Provisions Crate",
            "Frontier Munitions",
            "Neon Cybernetics",
            "Synthetic Compounds",
            "Starship Hull Alloys",
            "Exotic Resort Spirits",
            "Black-Market Tech",
            "Staryard Optics",
            "Iron",
            "Aluminum",
            "Titanium",
            "Uranium",
            "Helium-3",
            "Zero Wire",
            "Tau Grade Rheostat",
            "Vytinium Fuel Rod"
        ];
        // Substring keys that uniquely match both short menu names AND full GoodTokens names
        MATCH_KEYS = [
            "Bio-MedTech",
            "Luxury Consumer",
            "Refined Ore",
            "Heavy Mining Alloys",
            "Agri-Provisions",
            "Frontier Munitions",
            "Neon Cybernetics",
            "Synthetic Compounds",
            "Starship Hull Alloys",
            "Exotic Resort Spirits",
            "Black-Market Tech",
            "Staryard",
            "Iron",
            "Aluminum",
            "Titanium",
            "Uranium",
            "Helium-3",
            "Zero Wire",
            "Tau Grade Rheostat",
            "Vytinium Fuel Rod"
        ];
        MASSES = [
            "12 kg", "10 kg", "25 kg", "22 kg", "15 kg", "16 kg",
            "8 kg",  "10 kg", "24 kg", "12 kg", "14 kg", "9 kg",
            "0.6 kg", "0.5 kg", "0.7 kg", "0.8 kg", "0.5 kg", "0.7 kg", "1.0 kg", "2.0 kg"
        ];
        UNIT_KG = [
            12.0, 10.0, 25.0, 22.0, 15.0, 16.0,
            8.0,  10.0, 24.0, 12.0, 14.0, 9.0,
            0.6, 0.5, 0.7, 0.8, 0.5, 0.7, 1.0, 2.0
        ];
        HUB_SYSTEMS = [
            "Alpha Centauri", "Sol", "Cheyenne", "Volii", "Valo", "Porrima", "Kryx", "Narion"
        ];
        HUB_LOCATIONS = [
            "New Atlantis", "Cydonia", "Akila City", "Neon", "HopeTown", "Paradiso / Red Mile", "The Key", "Stroud-Eklund Staryard"
        ];
        HUB_PLANETS = [
            "Jemison", "Mars", "Akila", "Volii Alpha", "Polvo", "Porrima II", "Suvorov", "Deepala"
        ];
        BASE_PRICES = [
            1600, 1850, 1400, 1750, 1200, 2100, 2400, 1950, 2200, 1650, 2800, 2300,
            20, 24, 58, 68, 42, 95, 145, 1150
        ];
        LORE = [
            "Sterile biogels, trauma kits & automated diagnostic arrays from New Atlantis labs.",
            "High-margin luxury goods, tailored textiles & designer tech prized at resort worlds.",
            "Smelted industrial ore ingots palletized for rapid staryard and foundry fabrication.",
            "Reinforced structural alloy beams built for deep-core planetary mining rigs.",
            "Hydroponic rations, shelf-stable produce & livestock protein for frontier colonies.",
            "Mil-spec ballistics, sealed ammo cases & defensive ordnance from Freestar armories.",
            "Precision neural implants, micro-processors & cybernetic modules from Volii Alpha.",
            "Sealed laboratory reagents, polymer catalysts & specialized industrial compounds.",
            "Heavy titanium-composite armor plating forged for deep-space hull construction.",
            "Small-batch vintage liquors & luxury resort spirits distilled on Porrima II.",
            "Unregistered encrypted hardware & restricted contraband. High profit; customs risk.",
            "Multi-coated optical sensor arrays, targeting lenses & grav-drive alignment optics.",
            "Essential raw ferrous metal used across outpost frames and heavy fabrication.",
            "Lightweight structural alloy prized for ship habs, frames & colony construction.",
            "High-strength corrosion-resistant titanium for advanced hull & weapon mods.",
            "Dense fissile mineral core material fueling industrial reactors across the systems.",
            "Cryo-compressed Helium-3 isotope powering grav jumps and outpost generators.",
            "Zero-resistance superconductor filament essential for high-output ship electronics.",
            "Precision electromechanical regulator stabilizing high-voltage starship circuits.",
            "High-density Vytinium reactor fuel rod yielding top-tier inter-system margins."
        ];
        BEST_BUY = [
            "Alpha Centauri", "Alpha Centauri", "Sol", "Sol", "Cheyenne", "Cheyenne",
            "Volii", "Volii", "Valo", "Porrima", "Kryx", "Narion",
            "Sol / Cheyenne", "Sol / Valo", "Sol", "Sol / Kryx", "Sol / Porrima", "Narion", "Valo", "Volii"
        ];
        TOP_SELL = [
            "Cheyenne, Kryx, Sol", "Porrima, Volii", "Narion, Valo", "Narion, Cheyenne",
            "Sol, Kryx, Volii", "Kryx, Porrima", "Alpha Centauri, Cheyenne", "Sol, Narion",
            "Narion, Kryx", "Alpha Centauri, Volii", "Alpha Centauri, Volii", "Volii, Alpha Centauri",
            "Narion, Valo", "Alpha Centauri, Narion", "Narion, Valo", "Alpha Centauri, Volii",
            "Cheyenne, Kryx", "Volii, Valo", "Kryx, Narion", "Narion, Alpha Centauri"
        ];
    }

    static inline function asStr(v:Dynamic):String {
        return v == null ? "" : ("" + v);
    }

    public static function onSetData(view:Dynamic, data:Dynamic):Void {
        try {
            ensureInit();
            if (view == null || data == null) return;
            detectFont(view);

            // STRICT MOD ISOLATION: Only touch layout/cards for our 3 mods (detected via HTML tags).
            // Every vanilla Starfield terminal (Requests, door locks, Starware kiosks, logs) stays 100% vanilla!
            if (!isOurModMenu(data)) {
                restoreVanillaLayout(view, data);
                activeMode = 0;
                stopWatching(view);
                hideCard(view);
                return;
            }

            var hdr:String = trimStr(asStr(data.sHeader)).toUpperCase();
            var body:String = asStr(data.sBody);
            var hasIcons:Bool = (data.aIcons != null && data.aIcons.length > 0);
            activeView = view;
            activeData = data;
            lastSeenSelIdx = -999;

            if (hasIcons && data.bUseKioskLongEntry) {
                applyModTwoColumnLayout(view, data);
            } else {
                applyModFullPageDocLayout(view, data);
            }

            if (hdr.indexOf("ORDER DESK") >= 0 || (body.indexOf("Buy Price:") >= 0 && body.indexOf("Sell Price:") >= 0)) {
                activeMode = 2;
                stopWatching(view);
                renderOrderDesk(view, body);
                return;
            }
            if (hdr.indexOf("BEST TRADE ROUTES") >= 0) {
                activeMode = 3;
                startWatching(view);
                renderFromHoveredRoute(view, body);
                return;
            }
            if (hdr.indexOf("BULK HAUL CONTRACTS") >= 0 || hdr.indexOf("RUSH DELIVERIES") >= 0 || hdr.indexOf("RUSH CONTRACTS") >= 0) {
                activeMode = 4;
                startWatching(view);
                renderFromHoveredContract(view, body, hdr.indexOf("RUSH") >= 0);
                return;
            }
            if (hdr.indexOf("TRADE CRATES") >= 0 || hdr.indexOf("RESOURCES") >= 0 || hasCommodityIcons(data)) {
                activeMode = 1;
                startWatching(view);
                renderFromHoveredRow(view, body);
                return;
            }
            activeMode = 0;
            stopWatching(view);
            hideCard(view);
        } catch (e:Dynamic) {
        }
    }

    static function isOurModMenu(data:Dynamic):Bool {
        var body:String = asStr(data.sBody);
        if (body.indexOf("<font") >= 0 || body.indexOf("<b>") >= 0) return true;
        if (data.aIcons != null) {
            var n:Int = data.aIcons.length;
            var checkN:Int = n < 4 ? n : 4;
            for (i in 0...checkN) {
                var txt:String = asStr(data.aIcons[i].sIconName);
                if (txt.indexOf("<font") >= 0 || txt.indexOf("<b>") >= 0) return true;
            }
        }
        return false;
    }

    static function restoreVanillaLayout(view:Dynamic, data:Dynamic):Void {
        try {
            activeData = null;
            var hasBody:Bool = (data.sBody != null && asStr(data.sBody).length > 0);
            if (view.PageContents_mc != null) {
                view.PageContents_mc.x = 236.0;
                view.PageContents_mc.y = 156.0;
                view.PageContents_mc.visible = true;
                if (view.PageContentMask != null) {
                    view.PageContentMask.width = 1390.0;
                    view.PageContentMask.height = (data.aIcons == null || data.aIcons.length == 0) ? 564.0 : 240.0;
                }
            }
            if (view.PageIndicator != null) {
                view.PageIndicator.visible = true;
            }
            if (view.KioskButtonListContainer_mc != null) {
                view.KioskButtonListContainer_mc.x = hasBody ? 591.0 : 589.5;
                view.KioskButtonListContainer_mc.y = hasBody ? 561.1 : 337.1;
            }
        } catch (e:Dynamic) {}
    }

    static function applyModTwoColumnLayout(view:Dynamic, data:Dynamic):Void {
        try {
            // 1. Left Column: x=55, y=170, mask=655x710 px (ZERO private KioskView calls!)
            if (view.PageContents_mc != null) {
                view.PageContents_mc.x = 55.0;
                view.PageContents_mc.y = 170.0;
                if (view.PageContentMask != null) {
                    view.PageContentMask.width = 655.0;
                    view.PageContentMask.height = 710.0;
                }
            }
            // Reflow full body text cleanly into child 0 at 655x710 px @ 25 px (preserving all inline HTML colors)
            var bodyStr:String = asStr(data.sBody);
            if (bodyStr.length > 0 && view.PageContent != null && view.PageContent.numChildren > 0) {
                var pc:Dynamic = view.PageContent;
                var n:Int = pc.numChildren;
                for (i in 0...n) {
                    var ch:Dynamic = pc.getChildAt(i);
                    if (ch == null) continue;
                    if (i == 0 && ch.Text_tf != null) {
                        ch.visible = true;
                        ch.x = 0.0;
                        ch.y = 0.0;
                        var tf:TextField = ch.Text_tf;
                        tf.width = 655.0;
                        tf.height = 710.0;
                        tf.multiline = true;
                        tf.wordWrap = true;
                        tf.htmlText = bodyStr;
                        var fmt = new TextFormat();
                        fmt.size = 25;
                        fmt.leading = 6;
                        tf.setTextFormat(fmt);
                    } else {
                        ch.visible = false;
                    }
                }
                if (view.PageIndicator != null) view.PageIndicator.visible = false;
            }
            // 2. Right Column: x=780, y=170 using Mod-Only Frame 3 (uniform 0.72 scale -> 1,045 x 54 px crisp 24.5 px rows)
            if (view.KioskButtonListContainer_mc != null) {
                view.KioskButtonListContainer_mc.x = 780.0;
                view.KioskButtonListContainer_mc.y = 170.0;
                view.KioskButtonListContainer_mc.gotoAndStop(3);
            }
            if (view.ButtonList != null) {
                view.ButtonList.gotoAndStop(3);
                view.ButtonList.UpdateContainerRect();
                view.ButtonList.RecreateEntryClips();
                view.ButtonList.InitializeEntries(data.aIcons);
                if (view.ButtonList.selectedIndex < 0) {
                    view.ButtonList.SetInitSelection();
                }
            }
        } catch (e:Dynamic) {}
    }

    static function applyModFullPageDocLayout(view:Dynamic, data:Dynamic):Void {
        try {
            if (view.PageContents_mc != null) {
                view.PageContents_mc.x = 236.0;
                view.PageContents_mc.y = 156.0;
                if (view.PageContentMask != null) {
                    view.PageContentMask.width = 1390.0;
                    view.PageContentMask.height = 564.0;
                }
            }
            if (view.PageIndicator != null) view.PageIndicator.visible = true;
            if (data.sBody != null && asStr(data.sBody).length > 0) {
                tuneBodyTextSize(view, 26);
            }
        } catch (e:Dynamic) {}
    }

    static function tuneBodyTextSize(view:Dynamic, px:Int):Void {
        try {
            var pc:Dynamic = view.PageContent;
            if (pc == null) return;
            var fmt = new TextFormat();
            fmt.size = px;
            fmt.leading = 6;
            var n:Int = pc.numChildren;
            for (i in 0...n) {
                var ch:Dynamic = pc.getChildAt(i);
                if (ch != null && ch.Text_tf != null) {
                    var tf:TextField = ch.Text_tf;
                    tf.setTextFormat(fmt);
                }
            }
        } catch (e:Dynamic) {}
    }

    public static function onFocusChanged(view:Dynamic):Void {
        try {
            ensureInit();
            if (view == null || activeData == null) return;
            var data:Dynamic = activeData;
            if (!data.bUseKioskLongEntry) {
                hideCard(view);
                return;
            }
            var body:String = asStr(data.sBody);
            if (activeMode == 1) {
                renderFromHoveredRow(view, body);
            } else if (activeMode == 3) {
                renderFromHoveredRoute(view, body);
            } else if (activeMode == 4) {
                var hdr:String = trimStr(asStr(data.sHeader)).toUpperCase();
                renderFromHoveredContract(view, body, hdr.indexOf("RUSH") >= 0);
            }
        } catch (e:Dynamic) {
        }
    }

    static function startWatching(view:Dynamic):Void {
        try {
            var w:Sprite = cast view.getChildByName(WATCHER_NAME);
            if (w == null) {
                w = new Sprite();
                w.name = WATCHER_NAME;
                w.visible = false;
                w.mouseEnabled = false;
                view.addChild(w);
            }
            w.removeEventListener(Event.ENTER_FRAME, onEnterFrameTick);
            w.addEventListener(Event.ENTER_FRAME, onEnterFrameTick);
        } catch (e:Dynamic) {}
    }

    static function stopWatching(view:Dynamic):Void {
        try {
            var w:Dynamic = view.getChildByName(WATCHER_NAME);
            if (w != null) {
                w.removeEventListener(Event.ENTER_FRAME, onEnterFrameTick);
            }
        } catch (e:Dynamic) {}
    }

    static function onEnterFrameTick(e:Event):Void {
        try {
            if (activeView == null || activeData == null) return;
            if (activeMode != 1 && activeMode != 3 && activeMode != 4) return;
            var bl:Dynamic = activeView.ButtonList;
            if (bl == null) return;
            var idx:Int = bl.selectedIndex;
            if (idx != lastSeenSelIdx) {
                lastSeenSelIdx = idx;
                var body:String = asStr(activeData.sBody);
                if (activeMode == 1) {
                    renderFromHoveredRow(activeView, body);
                } else if (activeMode == 3) {
                    renderFromHoveredRoute(activeView, body);
                } else if (activeMode == 4) {
                    var hdr:String = trimStr(asStr(activeData.sHeader)).toUpperCase();
                    renderFromHoveredContract(activeView, body, hdr.indexOf("RUSH") >= 0);
                }
            }
        } catch (err:Dynamic) {}
    }

    static function hasCommodityIcons(data:Dynamic):Bool {
        try {
            if (data.aIcons != null && data.aIcons.length > 0) {
                var firstRow:String = stripHtml(asStr(data.aIcons[0].sIconName));
                if (firstRow.indexOf("BUY:") >= 0 && firstRow.indexOf("SELL:") >= 0 && matchGoodFromText(firstRow) >= 0) {
                    return true;
                }
            }
        } catch (e:Dynamic) {}
        return false;
    }

    static function detectFont(view:Dynamic):Void {
        try {
            var pc:Dynamic = view.PageContent;
            if (pc != null && pc.numChildren > 0) {
                var ch:Dynamic = pc.getChildAt(0);
                if (ch != null && ch.Text_tf != null) {
                    var fmt:TextFormat = ch.Text_tf.getTextFormat();
                    if (fmt == null || fmt.font == null || fmt.font.length == 0) {
                        fmt = ch.Text_tf.defaultTextFormat;
                    }
                    if (fmt != null && fmt.font != null && fmt.font.length > 0) {
                        cachedFont = fmt.font;
                    }
                }
            }
        } catch (e:Dynamic) {}
    }

    static function hideCard(view:Dynamic):Void {
        try {
            var card:Dynamic = view.getChildByName(CARD_NAME);
            if (card != null) card.visible = false;
            if (view.PageContents_mc != null) view.PageContents_mc.visible = true;
        } catch (e:Dynamic) {}
    }

    static function getOrCreateCard(view:Dynamic):Sprite {
        var existing:Dynamic = view.getChildByName(CARD_NAME);
        if (existing != null) {
            return cast existing;
        }
        var card = new Sprite();
        card.name = CARD_NAME;
        card.x = CARD_X;
        card.y = CARD_Y;
        card.mouseEnabled = false;
        card.mouseChildren = false;
        view.addChild(card);
        return card;
    }

    static function getThumb(idx:Int):BitmapData {
        if (idx < 0 || idx >= 20) idx = 0;
        if (thumbCache[idx] != null) return thumbCache[idx];
        var bd:BitmapData = switch (idx) {
            case 0:  new ExchangeThumb_0(576, 256);
            case 1:  new ExchangeThumb_1(576, 256);
            case 2:  new ExchangeThumb_2(576, 256);
            case 3:  new ExchangeThumb_3(576, 256);
            case 4:  new ExchangeThumb_4(576, 256);
            case 5:  new ExchangeThumb_5(576, 256);
            case 6:  new ExchangeThumb_6(576, 256);
            case 7:  new ExchangeThumb_7(576, 256);
            case 8:  new ExchangeThumb_8(576, 256);
            case 9:  new ExchangeThumb_9(576, 256);
            case 10: new ExchangeThumb_10(576, 256);
            case 11: new ExchangeThumb_11(576, 256);
            case 12: new ExchangeThumb_12(576, 256);
            case 13: new ExchangeThumb_13(576, 256);
            case 14: new ExchangeThumb_14(576, 256);
            case 15: new ExchangeThumb_15(576, 256);
            case 16: new ExchangeThumb_16(576, 256);
            case 17: new ExchangeThumb_17(576, 256);
            case 18: new ExchangeThumb_18(576, 256);
            default: new ExchangeThumb_19(576, 256);
        };
        thumbCache[idx] = bd;
        return bd;
    }

    static function getSelectedEntry(view:Dynamic):Dynamic {
        var entry:Dynamic = null;
        if (view.ButtonList != null) {
            entry = view.ButtonList.selectedEntry;
            if (entry == null) {
                var idx:Int = view.ButtonList.selectedIndex;
                if (idx >= 0 && activeData != null && activeData.aIcons != null && idx < activeData.aIcons.length) {
                    entry = activeData.aIcons[idx];
                }
            }
        }
        if (entry == null && activeData != null && activeData.aIcons != null && activeData.aIcons.length > 0) {
            entry = activeData.aIcons[0];
        }
        return entry;
    }

    static function renderFromHoveredRow(view:Dynamic, body:String):Void {
        var entry:Dynamic = getSelectedEntry(view);
        if (entry == null) {
            hideCard(view);
            return;
        }
        var rawRow:String = asStr(entry.sIconName);
        var cleanRow:String = stripHtml(rawRow);
        var goodIdx:Int = matchGoodFromText(cleanRow);
        if (goodIdx < 0 || goodIdx >= 20) {
            hideCard(view);
            return;
        }
        lastGoodIdx = goodIdx;

        var cleanBody:String = stripHtml(body);
        var buyP:Int = extractIntAfter(cleanRow, "BUY:");
        var sellP:Int = extractIntAfter(cleanRow, "SELL:");
        var stk:Int = extractIntAfter(cleanRow, "Stk:");
        var own:Int = extractIntAfter(cleanRow, "Own:");
        if (buyP <= 0) buyP = BASE_PRICES[goodIdx];
        if (sellP <= 0) sellP = Math.round(buyP * 0.9);
        if (stk < 0) stk = 0;
        if (own < 0) own = 0;

        var hub:String = extractLineAfter(cleanBody, "Hub:");
        var credits:String = extractLineAfter(cleanBody, "Credits:");
        var freeCargo:String = extractLineAfter(cleanBody, "Free Cargo:");

        var footLine1:String = (hub.length > 0 ? ("HUB: " + hub) : "LIVE MARKET TELEMETRY");
        var footLine2:String = "CREDITS: " + (credits.length > 0 ? credits : "--")
            + "   |   FREE CARGO: " + (freeCargo.length > 0 ? freeCargo : "--");
        var footHint:String = "Click row to open Buy / Sell Order Desk";

        drawCard(view, goodIdx, buyP, sellP, stk, own, footLine1, footLine2, footHint, false, false, "", "");
    }

    static function renderFromHoveredRoute(view:Dynamic, body:String):Void {
        var entry:Dynamic = getSelectedEntry(view);
        if (entry == null) {
            hideCard(view);
            return;
        }
        var cleanRow:String = stripHtml(asStr(entry.sIconName));
        // If hovering Refresh button (doesn't start with "#"), show Galactic News & full route sheet on left!
        if (cleanRow.indexOf("#") != 0) {
            hideCard(view);
            return;
        }
        var goodIdx:Int = matchGoodFromText(cleanRow);
        if (goodIdx < 0 || goodIdx >= 20) {
            hideCard(view);
            return;
        }
        lastGoodIdx = goodIdx;

        // Parse route rank #1..#5 to pull exact Buy Hub (BuyPr) -> Sell Hub (SellPr) from body
        var rankChar:String = cleanRow.charAt(1);
        var cleanBody:String = stripHtml(body);
        var routeLine:String = extractRouteHubLine(cleanBody, rankChar);

        var profKg:Int = extractIntAfter(cleanRow, "+");
        var tripProf:Int = extractIntAfter(cleanRow, "Trip: +");
        var buyP:Int = extractFirstParenInt(routeLine);
        var sellP:Int = extractLastParenInt(routeLine);
        if (buyP <= 0) buyP = BASE_PRICES[goodIdx];
        if (sellP <= 0) sellP = Math.round(buyP * 1.4);

        var foot1:String = routeLine.length > 0 ? routeLine : ("BUY: " + BEST_BUY[goodIdx] + " -> SELL: " + TOP_SELL[goodIdx]);
        var foot2:String = "PROFIT/KG: +" + fmtNum(profKg) + " cr/kg   |   FULL-HOLD TRIP: +" + fmtNum(tripProf) + " cr";
        var foot3:String = "Click route to jump straight to its Buy / Sell Order Desk";

        drawCard(view, goodIdx, buyP, sellP, profKg, tripProf, foot1, foot2, foot3, true, true, "+" + fmtNum(profKg) + "/kg", "+" + fmtNum(tripProf));
    }

    static function renderFromHoveredContract(view:Dynamic, body:String, isRush:Bool):Void {
        var entry:Dynamic = getSelectedEntry(view);
        if (entry == null) {
            hideCard(view);
            return;
        }
        var cleanRow:String = stripHtml(asStr(entry.sIconName));
        // Refresh / Abandon rows restore left status & feedback
        if (cleanRow.indexOf("Refresh") >= 0 || cleanRow.indexOf("Abandon") >= 0) {
            hideCard(view);
            return;
        }

        var cleanBody:String = stripHtml(body);
        var isDeliver:Bool = (cleanRow.indexOf("Deliver") >= 0);

        // Extract good index, quantity, destination hub, bonus, and time from row (or body for active rush deliver)
        var sourceTxt:String = cleanRow;
        if (isDeliver && isRush) {
            sourceTxt = cleanBody;
        }
        var goodIdx:Int = matchGoodFromText(sourceTxt);
        if (goodIdx < 0 || goodIdx >= 20) {
            hideCard(view);
            return;
        }
        lastGoodIdx = goodIdx;

        var qty:Int = extractQtyBeforeX(sourceTxt);
        if (qty <= 0) qty = 1;
        var bonus:Int = extractIntAfter(sourceTxt, "+");
        if (bonus < 0) bonus = 0;

        var hubIdx:Int = matchHubFromAfterArrow(sourceTxt);
        if (hubIdx < 0) hubIdx = matchHubFromText(sourceTxt);
        if (hubIdx < 0) hubIdx = 0;

        var timeStr:String = isRush ? "48 hours (RUSH)" : "72 hours (3 days)";
        var leftHrs:Int = extractHoursLeft(cleanRow);
        if (isDeliver && leftHrs > 0) {
            timeStr = leftHrs + " hours remaining";
        } else if (isDeliver && leftHrs == 0) {
            timeStr = "Active delivery";
        }

        var cargoSpace:String = extractLineAfter(cleanBody, "Cargo:");
        if (cargoSpace.length == 0 || cargoSpace.indexOf("/") < 0) {
            cargoSpace = extractLineAfter(cleanBody, "Ship Cargo:");
        }
        if (cargoSpace.length == 0) cargoSpace = "Home Ship Hold";

        drawMissionCard(view, goodIdx, qty, hubIdx, bonus, timeStr, cargoSpace, isRush, isDeliver);
    }

    static function drawMissionCard(
        view:Dynamic,
        goodIdx:Int,
        qty:Int,
        hubIdx:Int,
        bonus:Int,
        timeStr:String,
        cargoSpace:String,
        isRush:Bool,
        isDeliver:Bool
    ):Void {
        var card:Sprite = getOrCreateCard(view);
        while (card.numChildren > 0) card.removeChildAt(0);
        card.visible = true;
        if (view.PageContents_mc != null) view.PageContents_mc.visible = false;

        var g:Graphics = card.graphics;
        g.clear();

        var bandCol:Int = isRush ? 0xF59E0B : 0xFDE047;
        var tagCol:Int = isRush ? 0xFCA5A5 : 0xFDE047;
        var sysName:String = HUB_SYSTEMS[hubIdx];
        var locName:String = HUB_LOCATIONS[hubIdx];
        var planetName:String = HUB_PLANETS[hubIdx];
        var totalKg:Int = Math.round(qty * UNIT_KG[goodIdx]);
        var goodName:String = NAMES[goodIdx];

        // 1. Dark Mission Board Frame
        g.beginFill(0x111827, 0.96);
        g.lineStyle(1.5, bandCol, 0.85);
        g.drawRoundRect(0, 0, CARD_W, CARD_H, 6, 6);
        g.endFill();

        // 2. Top Solid Banner ("MISSION INFO" / "HIGH-STAKES RUSH INFO")
        g.lineStyle();
        g.beginFill(bandCol, 0.96);
        g.drawRect(1, 1, CARD_W - 2, 42);
        g.endFill();

        var hdrLabel:String = isDeliver
            ? (isRush ? "ACTIVE RUSH CONTRACT" : "ACTIVE CARGO CONTRACT")
            : (isRush ? "HIGH-STAKES RUSH INFO" : "MISSION INFO");
        addText(card, hdrLabel, 18, 8, CARD_W - 36, 28, 22, 0x0F172A, TextFormatAlign.LEFT);

        // 3. Title + Category + Left-bar Contract Brief
        var titleStr:String = "DELIVER " + qty + "x " + goodName.toUpperCase() + " TO " + locName.toUpperCase();
        addWrappedText(card, titleStr, 20, 52, CARD_W - 40, 52, 20, 0xF8FAFC);

        addText(card, isRush ? "HIGH-STAKES RUSH CARGO" : "CARGO", 20, 108, 360, 20, 14, tagCol, TextFormatAlign.LEFT);

        // Vertical accent bar next to contract brief (exact Mission Board style!)
        g.beginFill(bandCol, 0.9);
        g.drawRect(20, 134, 4, 52);
        g.endFill();

        var issuer:String = isRush ? "Maren Vance  |  Trade Guild Rush Dispatch" : "Galactic Exchange  |  Trade Guild Contract";
        var brief:String = qty + "x " + goodName + " (" + totalKg + " kg), delivered to " + locName + ", " + planetName + " in " + sysName + " system.";
        addText(card, issuer, 34, 132, CARD_W - 54, 20, 13, 0x94A3B8, TextFormatAlign.LEFT);
        addWrappedText(card, brief, 34, 152, CARD_W - 54, 40, 14, 0xE2E8F0);

        // 4. Recessed 3D Studio Cargo Preview (y=198..388, h=190)
        var vpX:Float = 20;
        var vpY:Float = 198;
        var vpW:Float = CARD_W - 40;
        var vpH:Float = 190;
        g.beginFill(0x0C121E, 1.0);
        g.lineStyle(1.0, 0x263B56, 1.0);
        g.drawRoundRect(vpX, vpY, vpW, vpH, 5, 5);
        g.endFill();

        var bd:BitmapData = getThumb(goodIdx);
        if (bd != null) {
            var bmp = new Bitmap(bd, PixelSnapping.AUTO, true);
            var sc:Float = (vpH - 6) / 256.0;
            bmp.scaleX = sc;
            bmp.scaleY = sc;
            bmp.x = vpX + Math.round((vpW - (576.0 * sc)) * 0.5);
            bmp.y = vpY + 3;
            card.addChild(bmp);
        }

        // 5. Horizontal Divider + 2-Column Mission Spec Grid (exact Mission Board layout!)
        g.lineStyle(1.2, 0x334155, 0.9);
        g.moveTo(16, 402);
        g.lineTo(CARD_W - 16, 402);

        var col1X:Float = 22;
        var col2X:Float = 358;
        var colW:Float = 312;

        // Row 1
        addText(card, "TARGET LOCATION", col1X, 416, colW, 18, 13, 0x94A3B8, TextFormatAlign.LEFT);
        addText(card, locName,           col1X, 436, colW, 24, 18, 0xF8FAFC, TextFormatAlign.LEFT);

        addText(card, "CARGO",                         col2X, 416, colW, 18, 13, 0x94A3B8, TextFormatAlign.LEFT);
        addText(card, totalKg + " kg (" + qty + "x)",  col2X, 436, colW, 24, 18, 0x7DD3FC, TextFormatAlign.LEFT);
        addText(card, "of " + goodName,                col2X, 460, colW, 20, 14, 0xCBD5E1, TextFormatAlign.LEFT);

        // Row 2
        addText(card, "TARGET PLANET", col1X, 492, colW, 18, 13, 0x94A3B8, TextFormatAlign.LEFT);
        addText(card, planetName,      col1X, 512, colW, 24, 18, 0xF8FAFC, TextFormatAlign.LEFT);

        addText(card, "TARGET SYSTEM", col2X, 492, colW, 18, 13, 0x94A3B8, TextFormatAlign.LEFT);
        addText(card, sysName,         col2X, 512, colW, 24, 18, 0xF8FAFC, TextFormatAlign.LEFT);

        // Row 3
        addText(card, "YOUR CARGO SPACE", col1X, 558, colW, 18, 13, 0x94A3B8, TextFormatAlign.LEFT);
        addText(card, cargoSpace,         col1X, 578, colW, 24, 18, 0x86EFAC, TextFormatAlign.LEFT);
        addText(card, "Current / Total",  col1X, 602, colW, 18, 13, 0x64748B, TextFormatAlign.LEFT);

        addText(card, "DELIVERY TIME", col2X, 558, colW, 18, 13, 0x94A3B8, TextFormatAlign.LEFT);
        addText(card, timeStr,         col2X, 578, colW, 24, 18, isRush ? 0xFCA5A5 : 0xF8FAFC, TextFormatAlign.LEFT);
        addText(card, isRush ? "2x Bonus + Rare Crate" : "Bonus + Market Sale", col2X, 602, colW, 18, 13, 0x94A3B8, TextFormatAlign.LEFT);

        // 6. Bottom Solid REWARD Bar (exact Mission Board footer!)
        g.lineStyle();
        g.beginFill(bandCol, 0.96);
        g.drawRect(1, CARD_H - 68, CARD_W - 2, 67);
        g.endFill();

        addText(card, "REWARD", 22, CARD_H - 52, 220, 34, 26, 0x0F172A, TextFormatAlign.LEFT);
        var rewardStr:String = "+" + fmtNum(bonus) + " cr" + (isRush ? " + CRATE" : "");
        addText(card, rewardStr, CARD_W - 380, CARD_H - 52, 358, 34, 26, 0x0F172A, TextFormatAlign.RIGHT);
    }

    static function extractQtyBeforeX(s:String):Int {
        var n:Int = s.length;
        for (i in 1...n) {
            if (s.charAt(i) == "x") {
                var prevC:Int = s.charCodeAt(i - 1);
                if (prevC >= 48 && prevC <= 57) {
                    var start:Int = i - 1;
                    while (start > 0 && s.charCodeAt(start - 1) >= 48 && s.charCodeAt(start - 1) <= 57) {
                        start -= 1;
                    }
                    var val:Int = 0;
                    for (k in start...i) val = val * 10 + (s.charCodeAt(k) - 48);
                    if (val > 0) return val;
                }
            }
        }
        return -1;
    }

    static function extractHoursLeft(s:String):Int {
        var idx:Int = s.indexOf("h left");
        if (idx <= 0) return -1;
        var end:Int = idx;
        var start:Int = end - 1;
        while (start >= 0 && s.charCodeAt(start) >= 48 && s.charCodeAt(start) <= 57) start -= 1;
        start += 1;
        if (start >= end) return -1;
        var val:Int = 0;
        for (k in start...end) val = val * 10 + (s.charCodeAt(k) - 48);
        return val;
    }

    static function matchHubFromAfterArrow(s:String):Int {
        var arrow:Int = s.indexOf("->");
        if (arrow < 0) return -1;
        return matchHubFromText(s.substring(arrow + 2));
    }

    static function matchHubFromText(s:String):Int {
        for (i in 0...8) {
            if (s.indexOf(HUB_SYSTEMS[i]) >= 0 || s.indexOf(HUB_LOCATIONS[i]) >= 0) {
                return i;
            }
        }
        return -1;
    }

    static function renderOrderDesk(view:Dynamic, body:String):Void {
        var cleanBody:String = stripHtml(body);
        var firstLine:String = cleanBody;
        var nl:Int = cleanBody.indexOf("\n");
        if (nl >= 0) firstLine = cleanBody.substring(0, nl);
        var goodIdx:Int = matchGoodFromText(firstLine);
        if (goodIdx < 0) goodIdx = lastGoodIdx;
        if (goodIdx < 0 || goodIdx >= 20) goodIdx = 0;
        lastGoodIdx = goodIdx;

        var buyP:Int = extractIntAfter(cleanBody, "Buy Price:");
        var sellP:Int = extractIntAfter(cleanBody, "Sell Price:");
        var stk:Int = extractIntAfter(cleanBody, "Hub Stock:");
        var own:Int = extractIntAfter(cleanBody, "Owned:");
        if (buyP <= 0) buyP = BASE_PRICES[goodIdx];
        if (sellP <= 0) sellP = Math.round(buyP * 0.9);
        if (stk < 0) stk = 0;
        if (own < 0) own = 0;

        var avgLine:String = extractLineAfter(cleanBody, "Avg Cost:");
        var credits:String = extractLineAfter(cleanBody, "Credits:");
        var freeCargo:String = extractLineAfter(cleanBody, "Free Cargo:");
        var feedback:String = extractLastNonEmptyLine(cleanBody);
        if (feedback.indexOf("Free Cargo:") == 0 || feedback.indexOf("Credits:") == 0) {
            feedback = "Select Buy or Sell quantity on the right.";
        }

        var footLine1:String = "AVG COST: " + (avgLine.length > 0 ? avgLine : "0 cr");
        var footLine2:String = "CREDITS: " + (credits.length > 0 ? credits : "--")
            + "   |   FREE CARGO: " + (freeCargo.length > 0 ? freeCargo : "--");

        drawCard(view, goodIdx, buyP, sellP, stk, own, footLine1, footLine2, feedback, true, false, "", "");
    }

    static function drawCard(
        view:Dynamic,
        goodIdx:Int,
        buyP:Int,
        sellP:Int,
        stk:Int,
        own:Int,
        foot1:String,
        foot2:String,
        foot3:String,
        highlightFooter:Bool,
        isRouteMode:Bool,
        tile3Override:String,
        tile4Override:String
    ):Void {
        var card:Sprite = getOrCreateCard(view);
        while (card.numChildren > 0) card.removeChildAt(0);
        card.visible = true;
        if (view.PageContents_mc != null) view.PageContents_mc.visible = false;

        var baseP:Int = BASE_PRICES[goodIdx];
        var refPrice:Int = isRouteMode ? sellP : buyP;
        var pct:Int = baseP > 0 ? Math.round((refPrice * 100.0) / baseP) : 100;
        var deltaPct:Int = pct - 100;

        var accentColor:Int = 0x38BDF8;
        var badgeText:String = "STEADY";
        var adviceText:String = "FAIR MARKET";
        if (isRouteMode) {
            accentColor = 0x4ADE80;
            badgeText = "TOP ROUTE (+" + (deltaPct > 0 ? deltaPct : 25) + "%)";
            adviceText = "HIGH ARBITRAGE";
        } else if (pct <= 86) {
            accentColor = 0xF87171;
            badgeText = "DEMAND DOWN (" + deltaPct + "%)";
            adviceText = "CHEAP BUY";
        } else if (pct <= 116) {
            accentColor = 0x38BDF8;
            badgeText = "STEADY (" + (deltaPct >= 0 ? "+" : "") + deltaPct + "%)";
            adviceText = "FAIR MARKET";
        } else if (pct <= 148) {
            accentColor = 0x4ADE80;
            badgeText = "HIGH DEMAND (+" + deltaPct + "%)";
            adviceText = "GOOD SELL";
        } else {
            accentColor = 0x22C55E;
            badgeText = "NEWS SURGE (+" + deltaPct + "%)";
            adviceText = "PEAK SELL";
        }

        var g:Graphics = card.graphics;
        g.clear();

        // 1. Main Dark Starfield HUD Frame
        g.beginFill(0x0B1220, 0.96);
        g.lineStyle(1.5, 0x2A3F5A, 0.95);
        g.drawRoundRect(0, 0, CARD_W, CARD_H, 8, 8);
        g.endFill();

        g.lineStyle();
        g.beginFill(accentColor, 0.95);
        g.drawRect(2, 2, CARD_W - 4, 4);
        g.endFill();

        drawCornerBracket(g, 6, 10, 14, 1, 1, accentColor);
        drawCornerBracket(g, CARD_W - 6, 10, 14, -1, 1, accentColor);
        drawCornerBracket(g, 6, CARD_H - 6, 14, 1, -1, 0x475569);
        drawCornerBracket(g, CARD_W - 6, CARD_H - 6, 14, -1, -1, 0x475569);

        // 2. Header
        var isCrate:Bool = (goodIdx < 12);
        var catText:String = isCrate ? "BULK TRADE CRATE" : "RESOURCE / PART";
        var catColor:Int = isCrate ? 0x38BDF8 : 0xC084FC;

        addText(card, catText + "   |   MASS: " + MASSES[goodIdx], 20, 14, 410, 22, 14, catColor, TextFormatAlign.LEFT);
        addText(card, NAMES[goodIdx], 20, 36, 430, 36, 26, 0xF8FAFC, TextFormatAlign.LEFT);

        g.beginFill(accentColor, 0.18);
        g.lineStyle(1.2, accentColor, 0.9);
        g.drawRoundRect(CARD_W - 234, 18, 214, 34, 6, 6);
        g.endFill();
        addText(card, badgeText, CARD_W - 230, 24, 206, 24, 14, accentColor, TextFormatAlign.CENTER);

        // 3. Recessed 3D Studio Viewport
        var vpX:Float = 20;
        var vpY:Float = 80;
        var vpW:Float = CARD_W - 40;
        var vpH:Float = 250;

        g.beginFill(0x0C121E, 1.0);
        g.lineStyle(1.0, 0x1E334D, 1.0);
        g.drawRoundRect(vpX, vpY, vpW, vpH, 6, 6);
        g.endFill();

        var bd:BitmapData = getThumb(goodIdx);
        if (bd != null) {
            var bmp = new Bitmap(bd, PixelSnapping.AUTO, true);
            var targetH:Float = vpH - 6;
            var sc:Float = targetH / 256.0;
            bmp.scaleX = sc;
            bmp.scaleY = sc;
            bmp.x = vpX + Math.round((vpW - (576.0 * sc)) * 0.5);
            bmp.y = vpY + 3;
            card.addChild(bmp);
        }

        var overlay = new Sprite();
        var og:Graphics = overlay.graphics;
        drawCornerBracket(og, vpX + 10, vpY + 10, 12, 1, 1, 0x38BDF8);
        drawCornerBracket(og, vpX + vpW - 10, vpY + 10, 12, -1, 1, 0x38BDF8);
        drawCornerBracket(og, vpX + 10, vpY + vpH - 10, 12, 1, -1, 0x38BDF8);
        drawCornerBracket(og, vpX + vpW - 10, vpY + vpH - 10, 12, -1, -1, 0x38BDF8);
        card.addChild(overlay);

        addText(card, "GALACTIC BASE: " + fmtNum(baseP) + " cr", vpX + vpW - 226, vpY + vpH - 26, 216, 20, 13, 0x94A3B8, TextFormatAlign.RIGHT);

        // 4. Four Live Telemetry Tiles
        var tileY:Float = 342;
        var tileH:Float = 74;
        var gap:Float = 8;
        var tileW:Float = (vpW - gap * 3) / 4.0;

        if (isRouteMode) {
            drawStatTile(card, g, vpX + (tileW + gap) * 0, tileY, tileW, tileH, "BUY LOW",   fmtNum(buyP) + " cr", 0xFDE047);
            drawStatTile(card, g, vpX + (tileW + gap) * 1, tileY, tileW, tileH, "SELL HIGH", fmtNum(sellP) + " cr", 0x86EFAC);
            drawStatTile(card, g, vpX + (tileW + gap) * 2, tileY, tileW, tileH, "PROFIT/KG", tile3Override, 0x4ADE80);
            drawStatTile(card, g, vpX + (tileW + gap) * 3, tileY, tileW, tileH, "TRIP EST",  tile4Override, 0xF8FAFC);
        } else {
            drawStatTile(card, g, vpX + (tileW + gap) * 0, tileY, tileW, tileH, "LIVE BUY",  fmtNum(buyP) + " cr", 0xFDE047);
            drawStatTile(card, g, vpX + (tileW + gap) * 1, tileY, tileW, tileH, "LIVE SELL", fmtNum(sellP) + " cr", 0x86EFAC);
            drawStatTile(card, g, vpX + (tileW + gap) * 2, tileY, tileW, tileH, "HUB STOCK", fmtNum(stk) + " u",   0x7DD3FC);
            drawStatTile(card, g, vpX + (tileW + gap) * 3, tileY, tileW, tileH, "IN HOLD",   fmtNum(own) + " u",   0xF8FAFC);
        }

        // 5. Supply / Demand Price Gauge Bar
        var barY:Float = 428;
        addText(card, isRouteMode ? "SELL HUB PRICE VS GALACTIC BASE" : "PRICE INDEX VS GALACTIC BASE", vpX, barY, 340, 20, 13, 0x94A3B8, TextFormatAlign.LEFT);
        addText(card, pct + "% OF BASE  (" + adviceText + ")", vpX + 320, barY, vpW - 320, 20, 13, accentColor, TextFormatAlign.RIGHT);

        var trackY:Float = barY + 24;
        var trackH:Float = 12;
        g.beginFill(0x162336, 1.0);
        g.lineStyle(1.0, 0x263B56, 1.0);
        g.drawRoundRect(vpX, trackY, vpW, trackH, 4, 4);
        g.endFill();

        var norm:Float = (pct - 50.0) / 130.0;
        if (norm < 0.05) norm = 0.05;
        if (norm > 1.0) norm = 1.0;
        var fillW:Float = Math.round((vpW - 4) * norm);
        g.lineStyle();
        g.beginFill(accentColor, 0.92);
        g.drawRoundRect(vpX + 2, trackY + 2, fillW, trackH - 4, 3, 3);
        g.endFill();

        var baseTickX:Float = vpX + Math.round(vpW * (50.0 / 130.0));
        g.lineStyle(2.0, 0xCBD5E1, 0.85);
        g.moveTo(baseTickX, trackY - 3);
        g.lineTo(baseTickX, trackY + trackH + 3);

        addText(card, "DEMAND DOWN (BUY)", vpX, trackY + 15, 175, 18, 12, 0xF87171, TextFormatAlign.LEFT);
        addText(card, "100% BASE", baseTickX - 60, trackY + 15, 120, 18, 12, 0x94A3B8, TextFormatAlign.CENTER);
        addText(card, "DEMAND UP (SELL)", vpX + vpW - 175, trackY + 15, 175, 18, 12, 0x4ADE80, TextFormatAlign.RIGHT);

        // 6. Lore & Trade Route Intel Box
        var infoY:Float = 492;
        var infoH:Float = 126;
        g.beginFill(0x101A2B, 0.95);
        g.lineStyle(1.0, 0x223650, 1.0);
        g.drawRoundRect(vpX, infoY, vpW, infoH, 6, 6);
        g.endFill();

        addWrappedText(card, LORE[goodIdx], vpX + 14, infoY + 10, vpW - 28, 48, 16, 0xE2E8F0);

        g.lineStyle(1.0, 0x1E334D, 0.9);
        g.moveTo(vpX + 14, infoY + 64);
        g.lineTo(vpX + vpW - 14, infoY + 64);

        addText(card, "BEST BUY:", vpX + 14, infoY + 72, 110, 22, 14, 0x94A3B8, TextFormatAlign.LEFT);
        addText(card, BEST_BUY[goodIdx], vpX + 124, infoY + 72, vpW - 138, 22, 15, 0x86EFAC, TextFormatAlign.LEFT);

        addText(card, "TOP SELL:", vpX + 14, infoY + 96, 110, 22, 14, 0x94A3B8, TextFormatAlign.LEFT);
        addText(card, TOP_SELL[goodIdx], vpX + 124, infoY + 96, vpW - 138, 22, 15, 0xFDE047, TextFormatAlign.LEFT);

        // 7. Dynamic Context Footer
        var footY:Float = 628;
        var footH:Float = 76;
        g.beginFill(0x0E1726, 0.98);
        g.lineStyle(1.0, highlightFooter ? accentColor : 0x223650, highlightFooter ? 0.75 : 1.0);
        g.drawRoundRect(vpX, footY, vpW, footH, 6, 6);
        g.endFill();

        addText(card, foot1, vpX + 14, footY + 7,  vpW - 28, 22, 15, highlightFooter ? 0xFDE047 : 0x7DD3FC, TextFormatAlign.LEFT);
        addText(card, foot2, vpX + 14, footY + 29, vpW - 28, 20, 14, 0xE2E8F0, TextFormatAlign.LEFT);
        addText(card, foot3, vpX + 14, footY + 50, vpW - 28, 20, 13, highlightFooter ? 0x86EFAC : 0x94A3B8, TextFormatAlign.LEFT);
    }

    static function drawStatTile(
        card:Sprite, g:Graphics, x:Float, y:Float, w:Float, h:Float,
        label:String, val:String, valColor:Int
    ):Void {
        g.beginFill(0x131F33, 0.98);
        g.lineStyle(1.0, 0x243854, 1.0);
        g.drawRoundRect(x, y, w, h, 5, 5);
        g.endFill();
        addText(card, label, x + 8, y + 10, w - 16, 18, 13, 0x94A3B8, TextFormatAlign.CENTER);
        addText(card, val,   x + 6, y + 32, w - 12, 32, 22, valColor, TextFormatAlign.CENTER);
    }

    static function drawCornerBracket(g:Graphics, x:Float, y:Float, arm:Float, dx:Int, dy:Int, col:Int):Void {
        g.lineStyle(2.0, col, 0.85);
        g.moveTo(x, y + arm * dy);
        g.lineTo(x, y);
        g.lineTo(x + arm * dx, y);
    }

    static function addText(
        parent:Sprite, txt:String, x:Float, y:Float, w:Float, h:Float,
        size:Int, color:Int, align:TextFormatAlign
    ):TextField {
        var tf = new TextField();
        tf.x = x;
        tf.y = y;
        tf.width = w;
        tf.height = h;
        tf.selectable = false;
        tf.mouseEnabled = false;
        tf.embedFonts = true;
        tf.antiAliasType = AntiAliasType.ADVANCED;
        var fmt = new TextFormat(cachedFont, size, color, false);
        fmt.align = align;
        tf.defaultTextFormat = fmt;
        tf.text = txt;
        parent.addChild(tf);
        return tf;
    }

    static function addWrappedText(
        parent:Sprite, txt:String, x:Float, y:Float, w:Float, h:Float,
        size:Int, color:Int
    ):TextField {
        var tf = new TextField();
        tf.x = x;
        tf.y = y;
        tf.width = w;
        tf.height = h;
        tf.multiline = true;
        tf.wordWrap = true;
        tf.selectable = false;
        tf.mouseEnabled = false;
        tf.embedFonts = true;
        tf.antiAliasType = AntiAliasType.ADVANCED;
        var fmt = new TextFormat(cachedFont, size, color, false);
        fmt.leading = 3;
        tf.defaultTextFormat = fmt;
        tf.text = txt;
        parent.addChild(tf);
        return tf;
    }

    static function stripHtml(s:String):String {
        if (s == null) return "";
        var out:String = "";
        var inTag:Bool = false;
        var i:Int = 0;
        var n:Int = s.length;
        while (i < n) {
            var ch:String = s.charAt(i);
            if (ch == "<") {
                inTag = true;
            } else if (ch == ">") {
                inTag = false;
            } else if (!inTag) {
                out += ch;
            }
            i += 1;
        }
        return out;
    }

    static function extractIntAfter(s:String, marker:String):Int {
        var idx:Int = s.indexOf(marker);
        if (idx < 0) return -1;
        var p:Int = idx + marker.length;
        var n:Int = s.length;
        while (p < n && (s.charAt(p) == " " || s.charAt(p) == "\t")) p += 1;
        var neg:Bool = false;
        if (p < n && s.charAt(p) == "-") { neg = true; p += 1; }
        var val:Int = 0;
        var found:Bool = false;
        while (p < n) {
            var c:Int = s.charCodeAt(p);
            if (c >= 48 && c <= 57) {
                val = val * 10 + (c - 48);
                found = true;
            } else if (c == 44) {
            } else {
                break;
            }
            p += 1;
        }
        if (!found) return -1;
        return neg ? -val : val;
    }

    static function extractRouteHubLine(body:String, rankChar:String):String {
        var lines:Array<String> = body.split("\n");
        var marker:String = rankChar + ".";
        for (i in 0...lines.length) {
            var t:String = trimStr(lines[i]);
            if (t.indexOf(marker) == 0 && (i + 1) < lines.length) {
                return trimStr(lines[i + 1]);
            }
        }
        return "";
    }

    static function extractFirstParenInt(s:String):Int {
        var p:Int = 0;
        while (p < s.length) {
            var open:Int = s.indexOf("(", p);
            if (open < 0) return -1;
            var v:Int = extractIntAfter(s.substring(open), "(");
            if (v > 0) return v;
            p = open + 1;
        }
        return -1;
    }

    static function extractLastParenInt(s:String):Int {
        var lastVal:Int = -1;
        var p:Int = 0;
        while (p < s.length) {
            var open:Int = s.indexOf("(", p);
            if (open < 0) break;
            var v:Int = extractIntAfter(s.substring(open), "(");
            if (v > 0) lastVal = v;
            p = open + 1;
        }
        return lastVal;
    }

    static function extractLineAfter(s:String, marker:String):String {
        var idx:Int = s.indexOf(marker);
        if (idx < 0) return "";
        var start:Int = idx + marker.length;
        var nl:Int = s.indexOf("\n", start);
        var cr:Int = s.indexOf("\r", start);
        var end:Int = s.length;
        if (nl >= 0 && nl < end) end = nl;
        if (cr >= 0 && cr < end) end = cr;
        return trimStr(s.substring(start, end));
    }

    static function extractLastNonEmptyLine(s:String):String {
        var lines:Array<String> = s.split("\n");
        var i:Int = lines.length - 1;
        while (i >= 0) {
            var t:String = trimStr(lines[i]);
            if (t.length > 0) return t;
            i -= 1;
        }
        return "";
    }

    static function matchGoodFromText(txt:String):Int {
        if (txt == null || txt.length == 0) return -1;
        var bestIdx:Int = -1;
        var bestLen:Int = 0;
        for (i in 0...20) {
            var key:String = MATCH_KEYS[i];
            if (txt.indexOf(key) >= 0 && key.length > bestLen) {
                bestIdx = i;
                bestLen = key.length;
            }
        }
        return bestIdx;
    }

    static function trimStr(s:String):String {
        var a:Int = 0;
        var b:Int = s.length;
        while (a < b && (s.charAt(a) == " " || s.charAt(a) == "\t" || s.charAt(a) == "\r" || s.charAt(a) == "\n")) a += 1;
        while (b > a && (s.charAt(b - 1) == " " || s.charAt(b - 1) == "\t" || s.charAt(b - 1) == "\r" || s.charAt(b - 1) == "\n")) b -= 1;
        return s.substring(a, b);
    }

    static function fmtNum(v:Int):String {
        var neg:Bool = v < 0;
        var s:String = "" + (neg ? -v : v);
        var out:String = "";
        var len:Int = s.length;
        for (i in 0...len) {
            if (i > 0 && ((len - i) % 3) == 0) out += ",";
            out += s.charAt(i);
        }
        return neg ? ("-" + out) : out;
    }
}
