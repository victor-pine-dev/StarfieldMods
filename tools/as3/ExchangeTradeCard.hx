import flash.display.Bitmap;
import flash.display.BitmapData;
import flash.display.Graphics;
import flash.display.PixelSnapping;
import flash.display.Sprite;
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
    static inline var CARD_X:Float = 64.0;
    static inline var CARD_Y:Float = 166.0;
    static inline var CARD_W:Float = 684.0;
    static inline var CARD_H:Float = 716.0;

    static var initialized:Bool;
    static var thumbCache:Array<BitmapData>;
    static var lastGoodIdx:Int;
    static var cachedFont:String;

    static var NAMES:Array<String>;
    static var MASSES:Array<String>;
    static var BASE_PRICES:Array<Int>;
    static var LORE:Array<String>;
    static var BEST_BUY:Array<String>;
    static var TOP_SELL:Array<String>;

    public static function main():Void {
    }

    static function ensureInit():Void {
        if (initialized) return;
        initialized = true;
        lastGoodIdx = 0;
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
        MASSES = [
            "12 kg", "10 kg", "25 kg", "22 kg", "15 kg", "16 kg",
            "8 kg",  "10 kg", "24 kg", "12 kg", "14 kg", "9 kg",
            "0.6 kg", "0.5 kg", "0.7 kg", "0.8 kg", "0.5 kg", "0.7 kg", "1.0 kg", "2.0 kg"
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
            if (!data.bUseKioskLongEntry) {
                hideCard(view);
                return;
            }
            var hdr:String = trimStr(asStr(data.sHeader)).toUpperCase();
            var body:String = asStr(data.sBody);

            if (hdr == "COMMODITY ORDER DESK") {
                renderOrderDesk(view, body);
                return;
            }
            if (hdr == "REGIONAL BULK TRADE CRATES" || hdr == "VANILLA RESOURCES & PARTS") {
                renderFromHoveredRow(view, body);
                return;
            }
            hideCard(view);
        } catch (e:Dynamic) {
        }
    }

    public static function onFocusChanged(view:Dynamic):Void {
        try {
            ensureInit();
            if (view == null || view.KioskData == null) return;
            var data:Dynamic = view.KioskData;
            if (!data.bUseKioskLongEntry) {
                hideCard(view);
                return;
            }
            var hdr:String = trimStr(asStr(data.sHeader)).toUpperCase();
            if (hdr == "REGIONAL BULK TRADE CRATES" || hdr == "VANILLA RESOURCES & PARTS") {
                var body:String = asStr(data.sBody);
                renderFromHoveredRow(view, body);
            }
        } catch (e:Dynamic) {
        }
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

    static function renderFromHoveredRow(view:Dynamic, body:String):Void {
        var entry:Dynamic = null;
        if (view.ButtonList != null) {
            entry = view.ButtonList.selectedEntry;
        }
        if (entry == null && view.KioskData != null && view.KioskData.aIcons != null && view.KioskData.aIcons.length > 0) {
            entry = view.KioskData.aIcons[0];
        }
        if (entry == null) {
            hideCard(view);
            return;
        }

        var iconId:Int = entry.iIconId;
        var goodIdx:Int = iconId - 200;
        if (goodIdx < 0 || goodIdx >= 20) {
            hideCard(view);
            return;
        }
        lastGoodIdx = goodIdx;

        var rawRow:String = asStr(entry.sIconName);
        var cleanRow:String = stripHtml(rawRow);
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

        drawCard(view, goodIdx, buyP, sellP, stk, own, footLine1, footLine2, footHint, false);
    }

    static function renderOrderDesk(view:Dynamic, body:String):Void {
        var cleanBody:String = stripHtml(body);
        var goodIdx:Int = matchGoodFromBody(cleanBody);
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

        drawCard(view, goodIdx, buyP, sellP, stk, own, footLine1, footLine2, feedback, true);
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
        isOrderDesk:Bool
    ):Void {
        var card:Sprite = getOrCreateCard(view);
        while (card.numChildren > 0) card.removeChildAt(0);
        card.visible = true;
        if (view.PageContents_mc != null) view.PageContents_mc.visible = false;

        var baseP:Int = BASE_PRICES[goodIdx];
        var pct:Int = baseP > 0 ? Math.round((buyP * 100.0) / baseP) : 100;
        var deltaPct:Int = pct - 100;

        var accentColor:Int = 0x38BDF8;
        var badgeText:String = "STEADY";
        var adviceText:String = "BALANCED";
        if (pct <= 86) {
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

        // Top color-coded status accent bar
        g.lineStyle();
        g.beginFill(accentColor, 0.95);
        g.drawRect(2, 2, CARD_W - 4, 4);
        g.endFill();

        // NASA-punk corner L-brackets
        drawCornerBracket(g, 6, 10, 14, 1, 1, accentColor);
        drawCornerBracket(g, CARD_W - 6, 10, 14, -1, 1, accentColor);
        drawCornerBracket(g, 6, CARD_H - 6, 14, 1, -1, 0x475569);
        drawCornerBracket(g, CARD_W - 6, CARD_H - 6, 14, -1, -1, 0x475569);

        // 2. Header: Category + Mass + Title + Demand Badge
        var isCrate:Bool = (goodIdx < 12);
        var catText:String = isCrate ? "BULK TRADE CRATE" : "RESOURCE / PART";
        var catColor:Int = isCrate ? 0x38BDF8 : 0xC084FC;

        addText(card, catText + "   |   MASS: " + MASSES[goodIdx], 20, 14, 410, 22, 14, catColor, true, TextFormatAlign.LEFT);
        addText(card, NAMES[goodIdx], 20, 36, 430, 36, 26, 0xF8FAFC, true, TextFormatAlign.LEFT);

        // Demand status pill on top-right
        g.beginFill(accentColor, 0.18);
        g.lineStyle(1.2, accentColor, 0.9);
        g.drawRoundRect(CARD_W - 234, 18, 214, 34, 6, 6);
        g.endFill();
        addText(card, badgeText, CARD_W - 230, 24, 206, 24, 14, accentColor, true, TextFormatAlign.CENTER);

        // 3. Recessed 3D Studio Viewport (x=20, y=80, w=644, h=250)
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

        // Viewport corner reticle ticks overlay
        var overlay = new Sprite();
        var og:Graphics = overlay.graphics;
        drawCornerBracket(og, vpX + 10, vpY + 10, 12, 1, 1, 0x38BDF8);
        drawCornerBracket(og, vpX + vpW - 10, vpY + 10, 12, -1, 1, 0x38BDF8);
        drawCornerBracket(og, vpX + 10, vpY + vpH - 10, 12, 1, -1, 0x38BDF8);
        drawCornerBracket(og, vpX + vpW - 10, vpY + vpH - 10, 12, -1, -1, 0x38BDF8);
        card.addChild(overlay);

        addText(card, "GALACTIC BASE: " + fmtNum(baseP) + " cr", vpX + vpW - 226, vpY + vpH - 26, 216, 20, 13, 0x94A3B8, false, TextFormatAlign.RIGHT);

        // 4. Four Live Telemetry Tiles (y=342, h=74)
        var tileY:Float = 342;
        var tileH:Float = 74;
        var gap:Float = 8;
        var tileW:Float = (vpW - gap * 3) / 4.0;

        drawStatTile(card, g, vpX + (tileW + gap) * 0, tileY, tileW, tileH, "LIVE BUY",  fmtNum(buyP) + " cr", 0xFDE047);
        drawStatTile(card, g, vpX + (tileW + gap) * 1, tileY, tileW, tileH, "LIVE SELL", fmtNum(sellP) + " cr", 0x86EFAC);
        drawStatTile(card, g, vpX + (tileW + gap) * 2, tileY, tileW, tileH, "HUB STOCK", fmtNum(stk) + " u",   0x7DD3FC);
        drawStatTile(card, g, vpX + (tileW + gap) * 3, tileY, tileW, tileH, "IN HOLD",   fmtNum(own) + " u",   0xF8FAFC);

        // 5. Supply / Demand Price Gauge Bar (y=428, h=56)
        var barY:Float = 428;
        addText(card, "PRICE INDEX VS GALACTIC BASE", vpX, barY, 340, 20, 13, 0x94A3B8, true, TextFormatAlign.LEFT);
        addText(card, pct + "% OF BASE  (" + adviceText + ")", vpX + 320, barY, vpW - 320, 20, 13, accentColor, true, TextFormatAlign.RIGHT);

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

        addText(card, "DEMAND DOWN (BUY)", vpX, trackY + 15, 175, 18, 12, 0xF87171, false, TextFormatAlign.LEFT);
        addText(card, "100% BASE", baseTickX - 60, trackY + 15, 120, 18, 12, 0x94A3B8, false, TextFormatAlign.CENTER);
        addText(card, "DEMAND UP (SELL)", vpX + vpW - 175, trackY + 15, 175, 18, 12, 0x4ADE80, false, TextFormatAlign.RIGHT);

        // 6. Lore & Trade Route Intel Box (y=492, h=126)
        var infoY:Float = 492;
        var infoH:Float = 126;
        g.beginFill(0x101A2B, 0.95);
        g.lineStyle(1.0, 0x223650, 1.0);
        g.drawRoundRect(vpX, infoY, vpW, infoH, 6, 6);
        g.endFill();

        addWrappedText(card, LORE[goodIdx], vpX + 14, infoY + 10, vpW - 28, 48, 16, 0xE2E8F0, false);

        g.lineStyle(1.0, 0x1E334D, 0.9);
        g.moveTo(vpX + 14, infoY + 64);
        g.lineTo(vpX + vpW - 14, infoY + 64);

        addText(card, "BEST BUY:", vpX + 14, infoY + 72, 110, 22, 14, 0x94A3B8, true, TextFormatAlign.LEFT);
        addText(card, BEST_BUY[goodIdx], vpX + 124, infoY + 72, vpW - 138, 22, 15, 0x86EFAC, true, TextFormatAlign.LEFT);

        addText(card, "TOP SELL:", vpX + 14, infoY + 96, 110, 22, 14, 0x94A3B8, true, TextFormatAlign.LEFT);
        addText(card, TOP_SELL[goodIdx], vpX + 124, infoY + 96, vpW - 138, 22, 15, 0xFDE047, true, TextFormatAlign.LEFT);

        // 7. Dynamic Context Footer (y=628, h=76)
        var footY:Float = 628;
        var footH:Float = 76;
        g.beginFill(0x0E1726, 0.98);
        g.lineStyle(1.0, isOrderDesk ? accentColor : 0x223650, isOrderDesk ? 0.75 : 1.0);
        g.drawRoundRect(vpX, footY, vpW, footH, 6, 6);
        g.endFill();

        addText(card, foot1, vpX + 14, footY + 7,  vpW - 28, 22, 15, isOrderDesk ? 0xFDE047 : 0x7DD3FC, true, TextFormatAlign.LEFT);
        addText(card, foot2, vpX + 14, footY + 29, vpW - 28, 20, 14, 0xE2E8F0, false, TextFormatAlign.LEFT);
        addText(card, foot3, vpX + 14, footY + 50, vpW - 28, 20, 13, isOrderDesk ? 0x86EFAC : 0x94A3B8, false, TextFormatAlign.LEFT);
    }

    static function drawStatTile(
        card:Sprite, g:Graphics, x:Float, y:Float, w:Float, h:Float,
        label:String, val:String, valColor:Int
    ):Void {
        g.beginFill(0x131F33, 0.98);
        g.lineStyle(1.0, 0x243854, 1.0);
        g.drawRoundRect(x, y, w, h, 5, 5);
        g.endFill();
        addText(card, label, x + 8, y + 10, w - 16, 18, 13, 0x94A3B8, true, TextFormatAlign.CENTER);
        addText(card, val,   x + 6, y + 32, w - 12, 32, 22, valColor, true, TextFormatAlign.CENTER);
    }

    static function drawCornerBracket(g:Graphics, x:Float, y:Float, arm:Float, dx:Int, dy:Int, col:Int):Void {
        g.lineStyle(2.0, col, 0.85);
        g.moveTo(x, y + arm * dy);
        g.lineTo(x, y);
        g.lineTo(x + arm * dx, y);
    }

    static function addText(
        parent:Sprite, txt:String, x:Float, y:Float, w:Float, h:Float,
        size:Int, color:Int, bold:Bool, align:TextFormatAlign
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
        size:Int, color:Int, bold:Bool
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

    static function matchGoodFromBody(cleanBody:String):Int {
        var firstLine:String = cleanBody;
        var nl:Int = cleanBody.indexOf("\n");
        if (nl >= 0) firstLine = cleanBody.substring(0, nl);
        var cr:Int = firstLine.indexOf("\r");
        if (cr >= 0) firstLine = firstLine.substring(0, cr);
        var bestIdx:Int = -1;
        var bestLen:Int = 0;
        for (i in 0...20) {
            var nm:String = NAMES[i];
            if (firstLine.indexOf(nm) >= 0 && nm.length > bestLen) {
                bestIdx = i;
                bestLen = nm.length;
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
