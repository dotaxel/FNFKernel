package kernel.game.notes.mod;

import kernel.system.util.KUpdater;
import kernel.system.util.IKUpdatable;
import kernel.game.notes.mod.events.MEventTimeline;
import format.as1.Constants.ActionCode;
import kernel.system.util.KMath;
import kernel.scenes.Gameplay;
import kernel.game.notes.mod.mods.ModProcessor;
import kernel.game.notes.mod.mods.MMod;
import haxe.ds.Either;

class Modman implements IKUpdatable {
	public static var instance:Modman;

	public static var MAX_MODS:Int = 512;
	public static var MAX_PLAYERS:Int = 8;
	public static var MAX_COLS:Int = 8;

	public var mods:ModProcessor;
	public var events:MEventTimeline;

	var strumLines:Array<StrumLine>;

	public function new() {
		instance = this;

		this.mods = new ModProcessor(this);
		this.events = new MEventTimeline(this);

		registerBasicMods();

		strumLines = [];

		KUpdater.register(this);
	}

	public function update(dt) {
		events.update(Gameplay.instance.audio.currentDecBeat);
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

	//////////////////////////////////////////////
	//                MODIFIER ZONE
	//////////////////////////////////////////////
	// TODO: maybe make an actual modifier class and convert it to structs at runtime
	// bc this is kinda messy ion fully like it
	// most of these modifier formulas come from the stepmania repo
	// https://github.com/stepmania/stepmania/blob/7cbaff8ce2dcbede32dd3d6f3f2d8fafeafd674e/src/ArrowEffects.cpp
	// while the formulas of modifiers from notitg were taken from this cool repo
	// https://github.com/159357159357asdfghjkl/V-Slice-Modchart-Renderer/blob/main/source/funkin/play/modchart/Modchart.hx
	inline function registerBasicMods() {
		final scrollMod:MMod = {
			name: "Scroll",
			type: WARP,
			fn: (data, output) -> {
				if (data.nTime == 0)
					return output;

				final scrollmod = data.inputs[0];
				final fScrollBPM = 600;
				final fMaxScrollBPM = 600;
				var fYOffset = data.yDistance;
				var fScrollSpeed = data.sSpeed;
				var noteBeat = data.nTime * (Gameplay.instance.audio.bpm * 4 / 60) / 4;
				final musicRate = 1;

				if (scrollmod == 0) // xmod
				{
					fYOffset = (noteBeat - data.mBeat) * 1;
					fYOffset *= ARROW_SPACING;
				} else if (scrollmod == 0.5) { // cmod
					final fSecondsUntilStep = data.nTime - data.mTime;
					final fBPS = fScrollBPM / 60 / musicRate;
					fYOffset = fSecondsUntilStep * fBPS * ARROW_SPACING;
					fScrollSpeed = 1;
				} else if (scrollmod == 1) { // mmod
					final readBPM = data.mBPM;
					fScrollSpeed = fMaxScrollBPM / (readBPM * musicRate);
					fYOffset = (noteBeat - data.mBeat) * 1;
					fYOffset *= ARROW_SPACING;
				}

				data.yDistance = fYOffset;
				data.sSpeed = fScrollSpeed;

				return output;
			},
			// 0 = xmod, 0.5 = mmod, 1 = cmod
			entries: ["scrollmod"]
		}
		final accelMods:MMod = {
			name: "Accel",
			type: WARP,
			fn: (data, output) -> {
				var boost = data.inputs[0];
				var brake = data.inputs[1];
				var wave = data.inputs[2];
				var wavePeriod = data.inputs[3];
				var parabolaY = data.inputs[4];

				var boomerang = data.inputs[5];
				var expand = data.inputs[6];
				var expandperiod = data.inputs[7];
				var tanexpand = data.inputs[8];
				var tanexpandperiod = data.inputs[9];

				var fYOffset = data.yDistance;
				var fScrollSpeed = data.sSpeed;
				var fYAdjust = 0.;
				var fPeakYOffsetOut = Math.POSITIVE_INFINITY;

				if (fYOffset < 0) {
					data.yDistance = fYOffset * fScrollSpeed * (1 + data.inputs[10]);
					return output;
				}

				if (boost != 0) {
					var fEffectHeight = 720;
					var fNewYOffset = fYOffset * 1.5 / ((fYOffset + fEffectHeight / 1.2) / fEffectHeight);
					var fAccelYAdjust = boost * (fNewYOffset - fYOffset);
					// TRICKY: Clamp this value, or else BOOST+BOOMERANG will draw a ton of arrows on the screen.
					fAccelYAdjust = hxd.Math.clamp(fAccelYAdjust, -400 * HEIGHT_FIX, 400 * HEIGHT_FIX);
					fYAdjust += fAccelYAdjust;
				}
				if (brake != 0) {
					var fEffectHeight = 720;
					var fScale = KMath.scaleNum(fYOffset, 0., fEffectHeight, 0, 1.);
					var fNewYOffset = fYOffset * fScale;
					var fBrakeYAdjust = brake * (fNewYOffset - fYOffset);
					// TRICKY: Clamp this value the same way as BOOST so that in BOOST+BRAKE, BRAKE doesn't overpower BOOST
					fBrakeYAdjust = hxd.Math.clamp(fBrakeYAdjust, -400 * HEIGHT_FIX, 400 * HEIGHT_FIX);
					fYAdjust += fBrakeYAdjust;
				}
				if (wave != 0)
					fYAdjust += wave * 20 * Math.sin(fYOffset / ((wavePeriod * 38) + 38));

				if (parabolaY != 0)
					fYAdjust += parabolaY * (fYOffset / ARROW_SIZE) * (fYOffset / ARROW_SIZE);

				fYOffset += fYAdjust;

				if (boomerang != 0) {
					var fPeakAtYOffset = 720 * 0.75; // zero point of boomerang function
					fPeakYOffsetOut = (-1 * fPeakAtYOffset * fPeakAtYOffset / 720) + 1.5 * fPeakAtYOffset;
					// bIsPastPeakOut = fYOffset < fPeakAtYOffset;

					var fBoomerangYOffset = (-1 * fYOffset * fYOffset / 720) + 1.5 * fYOffset;
					fYOffset += boomerang * (fBoomerangYOffset - fYOffset);
				}

				final expandSeconds = KMath.fmod(data.nTime - data.mTime, (Math.PI * 2) / (expandperiod + 1));

				if (expand != 0) {
					var fExpandMultiplier = KMath.scaleNum(Math.cos(expandSeconds * 3 * (expandperiod + 1)), -1, 1, 0.75, 1.75);
					fScrollSpeed *= KMath.scaleNum(expand, 0, 1, 1, fExpandMultiplier);
				}

				final tanexpandSeconds = KMath.fmod(data.nTime - data.mTime, (Math.PI * 2) / (tanexpandperiod + 1));

				if (tanexpand != 0) {
					var fTanExpandMultiplier = KMath.scaleNum(Math.tan(tanexpandSeconds * 3 * (tanexpandperiod + 1)), -1, 1, 0.75, 1.75);
					fScrollSpeed *= KMath.scaleNum(tanexpand, 0, 1, 1, fTanExpandMultiplier);
				}

				fYOffset *= fScrollSpeed * (1 + data.inputs[10]);

				data.yDistance = fYOffset;
				return output;
			},
			entries: [
				"boost",
				"brake",
				"wave",
				"wavePeriod",
				"parabolaY",
				"boomerang",
				"expand",
				"expandperiod",
				"tanexpand",
				"tanexpandperiod",
				"scrollspeedmult"
			]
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
		final drunkMod:MMod = {
			name: "Drunk",
			type: WARP,
			fn: (data, output) -> {
				// fuck u haxe compiler
				inline function angle(speed:Float, col:Int, offset:Float, col_frequency:Float, y_offset:Float, period:Float, offset_frequency:Float)
					return data.mTime * (1. + speed)
						+ col * ((offset * col_frequency) + col_frequency)
						+ y_offset * ((period * offset_frequency) + offset_frequency) / 720.;

				// regular drunk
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
				stride += 4;
				// tandrunk
				if (data.inputs[stride + 0] != .0)
					output.x += data.inputs[stride + 0] * Math.tan(angle(data.inputs[stride + 1], data.nColumn, data.inputs[stride + 2], 0.2, data.yDistance,
						data.inputs[stride + 3], 10.)) * ARROW_SIZE * 0.5;
				stride += 4;
				if (data.inputs[stride + 0] != .0)
					output.y += data.inputs[stride + 0] * Math.tan(angle(data.inputs[stride + 1], data.nColumn, data.inputs[stride + 2], 0.2, data.yDistance,
						data.inputs[stride + 3], 10.)) * ARROW_SIZE * 0.5;
				stride += 4;
				if (data.inputs[stride + 0] != .0)
					output.z += data.inputs[stride + 0] * Math.tan(angle(data.inputs[stride + 1], data.nColumn, data.inputs[stride + 2], 0.2, data.yDistance,
						data.inputs[stride + 3], 10.)) * ARROW_SIZE * 0.5;

				return output;
			},
			entries: [
				    "drunk",     "drunkSpeed",     "drunkoffset",     "drunkperiod",
				   "drunky",    "drunkySpeed",    "drunkyoffset",    "drunkyperiod",
				   "drunkz",    "drunkzSpeed",    "drunkzoffset",    "drunkzperiod",
				 "tandrunk",  "tandrunkSpeed",  "tandrunkoffset",  "tandrunkperiod",
				"tandrunky", "tandrunkySpeed", "tandrunkyoffset", "tandrunkyperiod",
				"tandrunkz", "tandrunkzSpeed", "tandrunkzoffset", "tandrunkzperiod"
			]
		};
		final tipsyMod:MMod = {
			name: "Tipsy",
			type: WARP,
			fn: (data, output) -> {
				inline function tipsy(col:Int, offset:Float, speed:Float) {
					var time = data.mTime;
					var time_times_timer = time * ((speed * 1.2) + 1.2);
					var time_times_offset_timer = time * 1.2;
					var arrow_times_offset_mag = ARROW_SIZE * 0.4;
					return time_times_timer + (col * ((offset * 1.8) + 1.8));
					// tipsy_offset_result[col] = Math.cos(time_times_offset_timer + (col * 2)) * arrow_times_offset_mag;
				}

				var col = data.nColumn;
				var arrow_times_mag = ARROW_SIZE * 0.4;

				var stride = 0;
				if (data.inputs[stride + 0] != 0)
					output.y += data.inputs[stride + 0] * arrow_times_mag * Math.cos(tipsy(col, data.inputs[stride + 1], data.inputs[stride + 2]));
				stride += 3;
				if (data.inputs[stride + 0] != 0)
					output.x += data.inputs[stride + 0] * arrow_times_mag * Math.cos(tipsy(col, data.inputs[stride + 1], data.inputs[stride + 2]));
				stride += 3;
				if (data.inputs[stride + 0] != 0)
					output.z += data.inputs[stride + 0] * arrow_times_mag * Math.cos(tipsy(col, data.inputs[stride + 1], data.inputs[stride + 2]));
				stride += 3;
				if (data.inputs[stride + 0] != 0)
					output.y += data.inputs[stride + 0] * arrow_times_mag * Math.tan(tipsy(col, data.inputs[stride + 1], data.inputs[stride + 2]));
				stride += 3;
				if (data.inputs[stride + 0] != 0)
					output.x += data.inputs[stride + 0] * arrow_times_mag * Math.tan(tipsy(col, data.inputs[stride + 1], data.inputs[stride + 2]));
				stride += 3;
				if (data.inputs[stride + 0] != 0)
					output.z += data.inputs[stride + 0] * arrow_times_mag * Math.tan(tipsy(col, data.inputs[stride + 1], data.inputs[stride + 2]));

				return output;
			},
			entries: [
				    "tipsy",     "tipsyoffset",     "tipsyspeed",
				   "tipsyx",    "tipsyxoffset",    "tipsyxspeed",
				   "tipsyz",    "tipsyzoffset",    "tipsyzspeed",
				 "tantipsy",  "tantipsyoffset",  "tantipsyspeed",
				"tantipsyx", "tantipsyxoffset", "tantipsyxspeed",
				"tantipsyz", "tantipsyzoffset", "tantipsyzspeed",
			]
		}
		final beatMod:MMod = {
			name: "Beat",
			type: WARP,
			fn: (data, output) -> {
				inline function angle(beat_offset:Float, beat_mult:Float):Float {
					var off = 0.;
					var position = data.mTime;
					var fAccelTime = 0.2;
					var fTotalTime = 0.5;
					var fBeat = ((data.mBeat + fAccelTime + beat_offset) * (beat_mult + 1));

					var bEvenBeat = (Std.int(fBeat) % 2) != 0;

					if (fBeat < 0)
						return 0;

					// -100.2 -> -0.2 -> 0.2
					fBeat -= KMath.truncate(fBeat);
					fBeat += 1;
					fBeat -= KMath.truncate(fBeat);

					if (fBeat >= fTotalTime)
						return 0;

					if (fBeat < fAccelTime) {
						off = KMath.scaleNum(fBeat, 0.0, fAccelTime, 0.0, 1.0);
						off *= off;
					} else
						/* fBeat < fTotalTime */ {
						off = KMath.scaleNum(fBeat, fAccelTime, fTotalTime, 1.0, 0.0);
						off = 1 - (1 - off) * (1 - off);
					}

					if (bEvenBeat)
						off *= -1;
					off *= 20.0;

					return off;
				}

				var stride = 0;
				if (data.inputs[stride + 0] != 0) {
					final fShift = angle(data.inputs[stride + 1],
						data.inputs[stride + 2]) * Math.sin(data.yDistance / ((data.inputs[stride + 3] * 15) + 15) + Math.PI / 2);
					output.x += data.inputs[stride + 0] * fShift;
				}
				stride += 4;
				if (data.inputs[stride + 0] != 0) {
					final fShift = angle(data.inputs[stride + 1],
						data.inputs[stride + 2]) * Math.sin(data.yDistance / ((data.inputs[stride + 3] * 15) + 15) + Math.PI / 2);
					output.y += data.inputs[stride + 0] * fShift;
				}
				stride += 4;
				if (data.inputs[stride + 0] != 0) {
					final fShift = angle(data.inputs[stride + 1],
						data.inputs[stride + 2]) * Math.sin(data.yDistance / ((data.inputs[stride + 3] * 15) + 15) + Math.PI / 2);
					output.z += data.inputs[stride + 0] * fShift;
				}

				return output;
			},
			entries: [
				 "beat",  "beatoffset",  "beatmult",  "beatperiod",
				"beaty", "beatyoffset", "beatymult", "beatyperiod",
				"beatz", "beatzoffset", "beatzmult", "beatzperiod"
			]
		}
		final bumpyMod:MMod = {
			name: "Bumpy",
			type: WARP,
			fn: (data, output) -> {
				inline function angle(y_offset:Float, offset:Float, period:Float):Float {
					return (y_offset + (100.0 * offset)) / ((period * 16.0) + 16.0);
				}

				var stride = 0;

				if (data.inputs[stride + 0] != 0)
					output.z += data.inputs[stride + 0] * 40 * Math.sin(angle(data.yDistance, data.inputs[stride + 1], data.inputs[stride + 2]));
				stride += 3;
				if (data.inputs[stride + 0] != 0)
					output.x += data.inputs[stride + 0] * 40 * Math.sin(angle(data.yDistance, data.inputs[stride + 1], data.inputs[stride + 2]));
				stride += 3;
				if (data.inputs[stride + 0] != 0)
					output.y += data.inputs[stride + 0] * 40 * Math.sin(angle(data.yDistance, data.inputs[stride + 1], data.inputs[stride + 2]));
				stride += 3;

				return output;
			},
			entries: [
				 "bumpy",  "bumpyoffset",  "bumpyperiod",
				"bumpyx", "bumpyxoffset", "bumpyxperiod",
				"bumpyy", "bumpyyoffset", "bumpyyperiod",
			]
		}

		final stealthMods:MMod = {
			name: "Stealth",
			type: WARP,
			fn: (data, output) -> {
				final hidden = data.inputs[0];
				final hiddenOffset = data.inputs[1];
				final sudden = data.inputs[2];
				final suddenOffset = data.inputs[3];
				final stealth = data.inputs[4];
				final blink = data.inputs[5];

				var fVisibleAdjust = 0.;
				var fYPos = data.yDistance;

				if (fYPos <= 0)
					return output;

				if (hidden != 0) {
					var fHiddenVisibleAdjust = KMath.scaleNum(fYPos, GetHiddenStartLine(hidden, sudden, hiddenOffset),
						GetHiddenEndLine(hidden, sudden, hiddenOffset), 0, -1);
					fHiddenVisibleAdjust = hxd.Math.clamp(fHiddenVisibleAdjust, -1, 0);
					fVisibleAdjust += hidden * fHiddenVisibleAdjust;
				}
				if (sudden != 0) {
					var fSuddenVisibleAdjust = KMath.scaleNum(fYPos, GetSuddenStartLine(hidden, sudden, suddenOffset),
						GetSuddenEndLine(hidden, sudden, suddenOffset), -1, 0);
					fSuddenVisibleAdjust = hxd.Math.clamp(fSuddenVisibleAdjust, -1, 0);
					fVisibleAdjust += sudden * fSuddenVisibleAdjust;
				}

				if (stealth != 0)
					fVisibleAdjust -= stealth;

				if (blink != 0) {
					var f = Math.sin(data.mTime * 10);
					f = KMath.quantize(f, 0.3333);
					fVisibleAdjust += KMath.scaleNum(f, 0, 1, -1, 0);
				}

				final fPercentVisible = hxd.Math.clamp(1 + fVisibleAdjust, 0., 1.);

				final fDistFromHalf = Math.abs(fPercentVisible - 0.5);
				final glow = hxd.Math.clamp(KMath.scaleNum(fDistFromHalf, 0, 0.5, 1.3, 0), 0, 1);

				output.r *= 1 - glow;
				output.g *= 1 - glow;
				output.b *= 1 - glow;
				output.a *= fPercentVisible;

				output.or += glow;
				output.og += glow;
				output.ob += glow;
				output.oa += glow * (1 - fPercentVisible);

				return output;
			},
			entries: ["hidden", "hiddenoffset", "sudden", "suddenoffset", "stealth", "blink"]
		};
		final zoomMods:MMod = {
			name: "Zoom",
			type: WARP,
			fn: (data, output) -> {
				var fYOffset = data.yDistance;

				var fZoomX = output.sx;
				var fZoomY = output.sy;

				var fZoom = 1.;

				var pulse = data.inputs[3];
				var pulseOffset = data.inputs[4];
				var pulsePeriod = data.inputs[5];
				var pulseInner = data.inputs[6];
				var pulseOuter = data.inputs[7];

				var fPulseInner = 1.0;
				if (pulseInner != 0 || pulseOuter != 0 || pulse != 0) {
					final perc = pulseInner == 0 ? pulse : pulseInner;
					fPulseInner = ((perc * 0.5) + 1);
					if (fPulseInner == 0) {
						fPulseInner = 0.01;
					}
				}

				if (pulseInner != 0 || pulseOuter != 0 || pulse != 0) {
					final perc = pulseOuter == 0 ? pulse : pulseOuter;
					final sine = Math.sin(((fYOffset + (100.0 * (pulseOffset))) / (0.4 * (ARROW_SIZE + (pulsePeriod * ARROW_SIZE)))));

					fZoom *= (sine * (perc * 0.5)) + fPulseInner;
				}

				// shrink mult
				if (data.inputs[8] != 0 && fYOffset >= 0)
					fZoom *= 1 / (1 + (fYOffset * (data.inputs[8] / 100.0)));

				// shrink linear
				if (data.inputs[9] != 0 && fYOffset >= 0)
					fZoom += fYOffset * (0.5 * data.inputs[9] / ARROW_SIZE);

				var fTinyPercent = data.inputs[0];
				if (fTinyPercent != 0) {
					fTinyPercent = Math.pow(0.5, fTinyPercent);
					fZoom *= fTinyPercent;
				}

				fTinyPercent = data.inputs[1];
				if (fTinyPercent != 0) {
					fTinyPercent = Math.pow(0.5, fTinyPercent);
					fZoomX *= fTinyPercent;
				}
				fTinyPercent = data.inputs[2];

				if (fTinyPercent != 0) {
					fTinyPercent = Math.pow(0.5, fTinyPercent);
					fZoomY *= fTinyPercent;
				}

				fZoomX *= fZoom;
				fZoomY *= fZoom;

				output.sx = fZoomX;
				output.sy = fZoomY;

				return output;
			},
			entries: [
				"tiny",
				"tinyx",
				"tinyy",
				"pulse",
				"pulseoffset",
				"pulseperiod",
				"pulseinner",
				"pulseouter",
				"shrinkMult",
				"shrinkLinear"
			]
		};
		final confusionMods:MMod = {
			name: "Confusion",
			type: WARP,
			fn: (data, output) -> {
				var fYOffset = data.yDistance;
				var stride = 0;
				var dizzyHolds = false;
				var shouldRotate = data.nLength <= 0;

				if (shouldRotate && data.inputs[stride + 1] != 0)
					output.rz += data.inputs[stride + 1] * 180.0 / Math.PI;

				if (shouldRotate && data.inputs[stride + 0] != 0) {
					var fConfRotation = data.mBeat;
					fConfRotation *= data.inputs[stride + 0];
					fConfRotation = KMath.fmod(fConfRotation, 2 * Math.PI);
					fConfRotation *= -180 / Math.PI;
					output.rz += fConfRotation;
				}
				if (shouldRotate && data.inputs[stride + 2] != 0) {
					var fNoteBeat = data.nTime * (Gameplay.instance.audio.bpm * 4 / 60) / 4;
					var fSongBeat = data.mBeat;
					var fDizzyRotation = fNoteBeat - fSongBeat;
					fDizzyRotation *= data.inputs[stride + 2];
					fDizzyRotation = KMath.fmod(fDizzyRotation, 2 * Math.PI);
					fDizzyRotation *= 180 / Math.PI;
					output.rz += fDizzyRotation;
				}
				stride += 3;
				if (shouldRotate && data.inputs[stride + 1] != 0)
					output.rx += data.inputs[stride + 1] * 180.0 / Math.PI;

				if (shouldRotate && data.inputs[stride + 0] != 0) {
					var fConfRotation = data.mBeat;
					fConfRotation *= data.inputs[stride + 0];
					fConfRotation = KMath.fmod(fConfRotation, 2 * Math.PI);
					fConfRotation *= -180 / Math.PI;
					output.rx += fConfRotation;
				}
				if (shouldRotate && data.inputs[stride + 2] != 0)
					output.rx += data.inputs[stride + 2] * fYOffset / 2;
				stride += 3;
				if (data.inputs[stride + 1] != 0)
					output.ry += data.inputs[stride + 1] * 180.0 / Math.PI;

				if (data.inputs[stride + 0] != 0) {
					var fConfRotation = data.mBeat;
					fConfRotation *= data.inputs[stride + 0];
					fConfRotation = KMath.fmod(fConfRotation, 2 * Math.PI);
					fConfRotation *= -180 / Math.PI;
					output.ry += fConfRotation;
				}
				if (data.inputs[stride + 2] != 0)
					output.ry += data.inputs[stride + 2] * fYOffset / 2;

				return output;
			},
			entries: [
				 "confusion",  "confusionoffset", "dizzy",
				"confusionx", "confusionxoffset",  "roll",
				"confusiony", "confusionyoffset", "twirl"
			]
		};
		final translateMod:MMod = {
			name: "Translate",
			type: WARP,
			fn: (data, output) -> {
				output.x += data.inputs[0];
				output.y += data.inputs[1];
				output.z += data.inputs[2];

				return output;
			},
			entries: ["x", "y", "z"]
		};

		// scroll mods
		mods.register(scrollMod);
		mods.register(accelMods);
		mods.register(reverseMods);

		// warp mods
		mods.register(drunkMod);
		mods.register(tipsyMod);
		mods.register(beatMod);
		mods.register(bumpyMod);

		//  other
		mods.register(stealthMods);
		mods.register(zoomMods);
		mods.register(confusionMods);

		mods.register(translateMod);
	}

	// itg values * fix factor
	inline static var HEIGHT_FIX = (720 / 480);
	inline static var CENTER_LINE_Y = 160 * HEIGHT_FIX;
	inline static var FADE_DIST_Y = 40 * HEIGHT_FIX;

	inline static function GetCenterLine() {
		/* Another mini hack: if EFFECT_MINI is on, then our center line is at
		 * eg. 320, not 160. */
		final fMiniPercent = 0;
		final fZoom = 1 - fMiniPercent * 0.5;
		return CENTER_LINE_Y / fZoom;
	}

	inline static function GetHiddenSudden(hidden:Float, sudden:Float)
		return hidden * sudden;

	inline static function GetHiddenEndLine(hidden:Float, sudden:Float, offset:Float) {
		return GetCenterLine() + FADE_DIST_Y * KMath.scaleNum(GetHiddenSudden(hidden, sudden), 0., 1., -1.0, -1.25) + GetCenterLine() * offset;
	}

	inline static function GetHiddenStartLine(hidden:Float, sudden:Float, offset:Float) {
		return GetCenterLine() + FADE_DIST_Y * KMath.scaleNum(GetHiddenSudden(hidden, sudden), 0., 1., 0.0, -0.25) + GetCenterLine() * offset;
	}

	inline static function GetSuddenEndLine(hidden:Float, sudden:Float, offset:Float) {
		return GetCenterLine() + FADE_DIST_Y * KMath.scaleNum(GetHiddenSudden(hidden, sudden), 0., 1., -0.0, 0.25) + GetCenterLine() * offset;
	}

	inline static function GetSuddenStartLine(hidden:Float, sudden:Float, offset:Float) {
		return GetCenterLine() + FADE_DIST_Y * KMath.scaleNum(GetHiddenSudden(hidden, sudden), 0., 1., 1.0, 1.25) + GetCenterLine() * offset;
	}

	inline static function GetReversePercentForColumn(iCol:Int, iNumCols:Int, reverse:Float, split:Float, alternate:Float, cross:Float) {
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

	// 64
	static var ARROW_SIZE:Float = Constants.NOTE_WIDTH;
	static var ARROW_SPACING:Float = Constants.NOTE_WIDTH;
}
