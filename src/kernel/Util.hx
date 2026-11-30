package kernel;

import kernel.game.arrows.Note;
import kernel.system.audio.IClockSource;
import hxd.res.Resource;
import hl.Bytes;
import bass.BASS;
import kernel.system.audio.Channel;

class Util
{
    inline public static function buildAudioStream(asset:Resource):Channel
    {
        var bytes = asset.entry.getBytes();
        var channel = BASS.stream_createfile(BASS_FILE_MEM, Bytes.fromBytes(bytes), 0, bytes.length, BASS_STREAM_DECODE);

        return {
            current: channel,
            buffer: bytes
        };
    }

    inline public static function calcNoteYPos(n:Note, clock:IClockSource, scrollSpeed:Float = 1)
    {
        return calcScroll(scrollSpeed) * (n.time - clock.getCurrentTime());
    }

    inline public static function calcHoldHeight(n:Note, clock:IClockSource, scrollSpeed:Float = 1)
    {
        return calcScroll(scrollSpeed) * (n.length);
    }

    inline public static function calcScroll(scrollSpeed:Float = 1)
    {
        return Constants.MS_PER_PIXEL * scrollSpeed * 1.3;
    }

    inline public static function pixelsToScroll(size:Float, scrollSpeed:Float = 1)
    {
        return size / calcScroll(scrollSpeed);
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