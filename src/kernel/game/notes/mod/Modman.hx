package kernel.game.notes.mod;

import kernel.system.util.KMath;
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

	// all these come from stepmania
	inline function registerBasicMods() {
		final accelMods:MMod = {
			name: "Accel",
			type: WARP,
			fn: (data, output) -> {
				var boost = data.inputs[0];
				var brake = data.inputs[1];
				var wave = data.inputs[2];
				var wavePeriod = data.inputs[3];
				var parabolaY = data.inputs[4];

				var fYOffset = data.yDistance;
				var fYAdjust = 0.;

				if (boost != 0) {
					var fEffectHeight = 720;
					var fNewYOffset = fYOffset * 1.5 / ((fYOffset + fEffectHeight / 1.2) / fEffectHeight);
					var fAccelYAdjust = boost * (fNewYOffset - fYOffset);
					// TRICKY: Clamp this value, or else BOOST+BOOMERANG will draw a ton of arrows on the screen.
					fAccelYAdjust = hxd.Math.clamp(fAccelYAdjust, -400, 400);
					fYAdjust += fAccelYAdjust;
				}
				if (brake != 0) {
					var fEffectHeight = 720;
					var fScale = KMath.scaleNum(fYOffset, 0., fEffectHeight, 0, 1.);
					var fNewYOffset = fYOffset * fScale;
					var fBrakeYAdjust = brake * (fNewYOffset - fYOffset);
					// TRICKY: Clamp this value the same way as BOOST so that in BOOST+BRAKE, BRAKE doesn't overpower BOOST
					fBrakeYAdjust = hxd.Math.clamp(fBrakeYAdjust, -400, 400);
					fYAdjust += fBrakeYAdjust;
				}
				if (wave != 0)
					fYAdjust += wave * 20 * Math.sin(fYOffset / ((wavePeriod * 38) + 38));

				if (parabolaY != 0)
					fYAdjust += parabolaY * (fYOffset / ARROW_SIZE) * (fYOffset / ARROW_SIZE);

				data.yDistance = fYOffset + fYAdjust;
				return output;
			},
			entries: ["boost", "brake", "wave", "wavePeriod", "parabolaY"]
		};
		final reverseMods:MMod = {
			name: "Reverse",
			type: WARP,
			fn: (data, output) -> {
				var fYReverseOffsetPixels = (720 - 75 - Constants.NOTE_WIDTH) - 75.;
				var fShiftOut = 1.;
				var fScaleOut = 1.;
				var fZoom = 1 - data.inputs[5] * 0.5;

				// don't divide by 0
				if (Math.abs(fZoom) < 0.01)
					fZoom = 0.01;

				final fPercentReverse = GetReversePercentForColumn(data.nColumn, data.dTotalColumns, data.inputs[0], data.inputs[1], data.inputs[2],
					data.inputs[3]);
				fShiftOut = KMath.scaleNum(fPercentReverse, 0., 1., -fYReverseOffsetPixels / fZoom / 2, fYReverseOffsetPixels / fZoom / 2);
				var fPercentCentered = data.inputs[4];
				fShiftOut = KMath.scaleNum(fPercentCentered, 0., 1., fShiftOut, 0.0);

				fScaleOut = KMath.scaleNum(fPercentReverse, 0., 1., 1., -1.);

				// GetYPos
				var f = data.yDistance;
				f *= fScaleOut;
				f += fShiftOut;

				f += fYReverseOffsetPixels / fZoom / 2;

				output.y += f;
				return output;
			},
			entries: ["reverse", "split", "alternate", "cross", "centered", "mini"]
		};
		final stealthMods:MMod = {
			name: "Stealth",
			type: WARP,
			fn: (data, output) -> {
			},
			entries: []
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

				var stride = 0;
				if (data.inputs[stride + 0] != .0)
					output.x += data.inputs[stride + 0] * Math.cos(angle(data.inputs[stride + 1], data.nColumn, data.inputs[stride + 2], 0.2, data.yDistance,
						data.inputs[stride + 3], 10.)) * ARROW_SIZE * 0.5;
				stride += 4;
				if (data.inputs[stride + 0] != .0)
					output.y += data.inputs[stride + 0] * Math.cos(angle(data.inputs[stride + 1], data.nColumn, data.inputs[stride + 2], 0.2, data.yDistance,
						data.inputs[stride + 3], 10.)) * ARROW_SIZE * 0.5;
				stride += 4;
				if (data.inputs[stride + 0] != .0)
					output.z += data.inputs[stride + 0] * Math.cos(angle(data.inputs[stride + 1], data.nColumn, data.inputs[stride + 2], 0.2, data.yDistance,
						data.inputs[stride + 3], 10.)) * ARROW_SIZE * 0.5;

				return output;
			},
			entries: [
				 "drunk",  "drunkSpeed",  "drunkoffset",  "drunkperiod",
				"drunky", "drunkySpeed", "drunkyoffset", "drunkyperiod",
				"drunkz", "drunkzSpeed", "drunkzoffset", "drunkzperiod"
			]
		};

		mods.register(accelMods);
		mods.register(reverseMods);
		mods.register(stealthMods);

		mods.register(drunkMod);
	}

	inline function GetReversePercentForColumn(iCol:Int, iNumCols:Int, reverse:Float, split:Float, alternate:Float, cross:Float) {
		var f = 0.;

		f += reverse;

		if (iCol >= iNumCols / 2)
			f += split;

		if ((iCol % 2) == 1)
			f += alternate;

		var iFirstCrossCol = iNumCols / 4;
		var iLastCrossCol = iNumCols - 1 - iFirstCrossCol;
		if (iCol >= iFirstCrossCol && iCol <= iLastCrossCol)
			f += cross;

		if (f > 2)
			f = KMath.fmod(f, 2);
		if (f > 1)
			f = KMath.scaleNum(f, 1., 2., 1., 0.);
		return f;
	}

	// TODO: insvestigate dis
	inline static var ARROW_SIZE:Int = 64;
}
