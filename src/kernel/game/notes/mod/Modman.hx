package kernel.game.notes.mod;

import kernel.scenes.Gameplay;
import kernel.game.notes.mod.mods.ModProcessor;
import kernel.game.notes.mod.mods.MMod;
import haxe.ds.Either;

class Modman {
	public static var instance:Modman;

	public static var MAX_MODS:Int = 512;
	public static var MAX_PLAYERS:Int = 8;
	public static var MAX_COLS:Int = 8;

	public var mods:ModProcessor;

	var strumLines:Array<StrumLine>;

	public function new() {
		instance = this;

		this.mods = new ModProcessor(this);
		registerBasicMods();

		strumLines = [];
	}

	public function setValueByName(value:Float, entryName:String, player:Int = -1, col:Int = -1) {
		inline function c(sl:StrumLine, p:Int)
			for (i in 0...sl.bStrum.length)
				if (col == -1 || col == i)
					mods.setValueByName(value, entryName, p, i);

		if (player == -1)
			for (p => sl in strumLines)
				c(sl, p);
		else if (player < strumLines.length)
			c(strumLines[player], player);
	}

	public function attachStrumlines(strumLines:Array<StrumLine>)
		for (s in strumLines)
			attachStrumline(s);

	public function attachStrumline(strumLine:StrumLine)
		strumLines.push(strumLine);

	function registerBasicMods() {
		final scrollMod:MMod = {
			name: "Scroll",
			type: WARP,
			fn: (data, output) -> {
				data.yDistance *= (1 + data.inputs[0]);

				output.y += data.yDistance;
				return output;
			},
			entries: ["scrollSpeed"]
		};
		final drunkMod:MMod = {
			name: "Drunk",
			type: WARP,
			fn: (data, output) -> {
				// fuck u haxe compiler
				inline function angle(speed:Float, col:Int, offset:Float, col_frequency:Float, y_offset:Float, period:Float, offset_frequency:Float)
					return data.mTime * (1. + speed)
						+ col * ((offset * col_frequency) + col_frequency)
						+ y_offset * ((period * offset_frequency) + offset_frequency) / 720.;

				output.x += data.inputs[0] * Math.cos(angle(data.inputs[1], data.nColumn, data.inputs[2], 0.2, data.yDistance, data.inputs[3],
					10.)) * ARROW_SIZE * 0.5;
				return output;
			},
			entries: ["drunk", "drunkSpeed", "drunkoffset", "drunkperiod"]
		};

		mods.register(scrollMod);
		mods.register(drunkMod);
	}

	// TODO: insvestigate dis
	inline static var ARROW_SIZE:Int = 64;
}
