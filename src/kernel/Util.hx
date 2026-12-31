package kernel;

import kernel.system.anim.KFrameCollection;
import h2d.col.Point;
import motion.easing.*;
import kernel.game.notes.Note;
import kernel.system.audio.IClockSource;
import hxd.res.Resource;
import hl.Bytes;
import bass.BASS;
import kernel.system.audio.KAudioChannel;
import h2d.animate.AnimateLibrary;
import h2d.col.Bounds;

class Util {
	static var COLOR_REGEX = ~/^(0x|#)(([A-F0-9]{2}){3,4})$/i;

	inline public static function colorFromString(str:String):Null<Int> {
		var result:Null<Int> = null;
		str = StringTools.trim(str);

		if (COLOR_REGEX.match(str)) {
			var hexColor:String = "0x" + COLOR_REGEX.matched(2);
			result = Std.parseInt(hexColor);
		}

		return result;
	}

	inline public static function sortDefaultThenAlphabetic(defaultValues:Array<String>, a:String, b:String):Int {
		if (a == b)
			return 0;
		if (defaultValues.contains(a) && defaultValues.contains(b)) {
			// Sort by index in defaultValues
			return defaultValues.indexOf(a) - defaultValues.indexOf(b);
		};
		if (defaultValues.contains(a))
			return -1;
		if (defaultValues.contains(b))
			return 1;
		return sortAlphabetic(a, b);
	}

	inline public static function sortAlphabetic(a:String, b:String):Int {
		a = a.toUpperCase();
		b = b.toUpperCase();

		// Sort alphabetically. Yes that's how this works.
		return a == b ? 0 : a > b ? 1 : -1;
	}

	inline public static function getAnimateAtlasMaxSize(lib:AnimateLibrary):Point @:privateAccess {
		var size = new Point();
		var b = new Bounds();

		for (item in lib.dictionary) {
			var timeline = item.timeline;
			for (i in 0...timeline.frameCount) {
				timeline.getBounds(i, false, b);
				if (b.isEmpty())
					continue;

				size.x = Math.max(size.x, b.width);
				size.y = Math.max(size.y, b.height);
			}
		}
		return size;
	}

	inline public static function buildAudioStream(asset:Resource):KAudioChannel {
		var bytes = asset.entry.getBytes();
		var channel = BASS.stream_createfile(BASS_FILE_MEM, Bytes.fromBytes(bytes), 0, bytes.length, BASS_STREAM_DECODE);

		return {
			current: channel,
			buffer: bytes
		};
	}

	static var _fakeDt:Null<Float>;

	inline public static function setFakeDeltaTime(dt:Null<Float> = null)
		_fakeDt = dt;

	inline public static function getDeltaTime() {
		return _fakeDt ?? hxd.Timer.dt;
	}

	inline public static function easeFromString(s:Null<String>):IEasing {
		if (s == null)
			return Linear.easeNone;

		return switch (s.toLowerCase()) {
			case "backin": Back.easeIn;
			case "backout": Back.easeOut;
			case "backinout": Back.easeInOut;

			case "bouncein": Bounce.easeIn;
			case "bounceout": Bounce.easeOut;
			case "bounceinout": Bounce.easeInOut;

			case "cubicin": Cubic.easeIn;
			case "cubicout": Cubic.easeOut;
			case "cubicinout": Cubic.easeInOut;

			case "elasticin": Elastic.easeIn;
			case "elasticout": Elastic.easeOut;
			case "elasticinout": Elastic.easeInOut;

			case "expoin": Expo.easeIn;
			case "expoout": Expo.easeOut;
			case "expoinout": Expo.easeInOut;

			case "linear", "linearnone", "none": Linear.easeNone;

			case "quadin": Quad.easeIn;
			case "quadout": Quad.easeOut;
			case "quadinout": Quad.easeInOut;

			case "quartin": Quart.easeIn;
			case "quartout": Quart.easeOut;
			case "quartinout": Quart.easeInOut;

			case "quintin": Quint.easeIn;
			case "quintout": Quint.easeOut;
			case "quintinout": Quint.easeInOut;

			case "sinein": Sine.easeIn;
			case "sineout": Sine.easeOut;
			case "sineinout": Sine.easeInOut;

			default: Linear.easeNone;
		}
	}

	inline public static function calcNoteXPos(lane:Int, spacing:Float)
		return lane * (Constants.NOTE_WIDTH * spacing);

	inline public static function calcNoteYPos(time:Float, clock:IClockSource, scrollSpeed:Float = 1)
		return calcScroll(scrollSpeed) * (time - clock.getCurrentTime());

	inline public static function calcHoldHeight(length:Float, clock:IClockSource, scrollSpeed:Float = 1)
		return calcScroll(scrollSpeed) * (length);

	inline public static function calcScroll(scrollSpeed:Float = 1)
		return Constants.MS_PER_PIXEL * scrollSpeed * 1;

	inline public static function pixelsToScroll(size:Float, scrollSpeed:Float = 1)
		return size / calcScroll(scrollSpeed);

	// https://github.com/HaxeFlixel/flixel/blob/91d16d375166e67a14a19bce41b7d5efec0469d9/flixel/util/FlxStringUtil.hx#L117
	public static function formatMoney(Amount:Float, ShowDecimal:Bool = true, EnglishStyle:Bool = true):String {
		var isNegative = Amount < 0;
		Amount = Math.abs(Amount);

		var string:String = "";
		var comma:String = "";
		var amount:Float = Math.ffloor(Amount);
		while (amount > 0) {
			if (string.length > 0 && comma.length <= 0)
				comma = (EnglishStyle ? "," : ".");

			var zeroes = "";
			var helper = amount - Math.ffloor(amount / 1000) * 1000;
			amount = Math.ffloor(amount / 1000);
			if (amount > 0) {
				if (helper < 100)
					zeroes += "0";
				if (helper < 10)
					zeroes += "0";
			}
			string = zeroes + helper + comma + string;
		}

		if (string == "")
			string = "0";

		if (ShowDecimal) {
			amount = Math.ffloor(Amount * 100) - (Math.ffloor(Amount) * 100);
			string += (EnglishStyle ? "." : ",");
			if (amount < 10)
				string += "0";
			string += amount;
		}

		if (isNegative)
			string = "-" + string;
		return string;
	}

	public static function getRamBytes():Float {
		return hl.Gc.stats().currentMemory;
	}

	// not rlly sure where i borrow those ones but im pretty sure i didnt make them !!
	// (i grabbed these from an old project of mine)
	inline public static function formatBytes(Bytes:Float, Precision:Int = 2):String {
		var units:Array<String> = ["B", "kB", "MB", "GB"];
		var curUnit = 0;
		while (Bytes >= 1024 && curUnit < units.length - 1) {
			Bytes /= 1024;
			curUnit++;
		}
		return roundDecimal(Bytes, Precision) + units[curUnit];
	}

	inline public static function roundDecimal(Value:Float, Precision:Int):Float {
		var mult:Float = 1;
		for (i in 0...Precision) {
			mult *= 10;
		}
		return Math.fround(Value * mult) / mult;
	}
}
