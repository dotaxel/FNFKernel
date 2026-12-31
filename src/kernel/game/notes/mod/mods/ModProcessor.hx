package kernel.game.notes.mod.mods;

import kernel.system.util.KUpdater;
import kernel.system.util.IKUpdatable;
import kernel.scenes.Gameplay;
import kernel.Util;
import kernel.game.notes.mod.mods.MModIO;
import kernel.game.notes.mod.Util.MProp;
import kernel.game.notes.Note;
import kernel.game.notes.Strum;
import haxe.ds.StringMap;
import haxe.ds.Vector;

// TODO: nodes, splines
class ModProcessor implements IKUpdatable {
	static var __entriesArray:Array<Float> = {
		final _ = [];
		_.resize(32);
		_;
	};

	var modLookup:StringMap<MMod>;
	var modList:Array<MMod>;

	var entryValues:Vector<Float>;

	public function new(modman:Modman) {
		modList = [];
		modLookup = new StringMap<MMod>();

		entryValues = new Vector(Modman.MAX_MODS * Modman.MAX_PLAYERS * Modman.MAX_COLS, 0.);

		KUpdater.register(this);
	}

	public function update(dt)
		for (mod in modList)
			if (mod.updateFn != null)
				mod.updateFn(dt);

	public function register(mod:Null<MMod>) {
		if (!validate(mod))
			return;

		mod.__entriesID = [];

		for (name in mod.entries)
			mod.__entriesID.push(rRegister(name));

		mod.__aliasesID = new Map<Int, Int>();
		if (mod.aliases != null)
			for (alias => dest in mod.aliases)
				mod.__aliasesID.set(rGetId(alias), rRegisterAlias(alias, dest));

		modLookup.set(mod.name, mod);
		modList.push(mod);
	}

	inline private function validate(mod:Null<MMod>):Bool {
		if (mod == null || mod.entries == null || mod.fn == null) {
			trace("Failed to register modifier: The given modifier its null or one of its properties is. ");
			return false;
		}

		if (modLookup.exists(mod.name)) {
			trace("Failed to register modifier: The name of the given modifier is already in the list, is it already added? ");
			return false;
		}

		return true;
	}

	inline public function setValue(value:Float, entryID:Int, player:Int, col:Int)
		entryValues[hashID(entryID, player, col)] = value;

	inline public function setValueByName(value:Float, entryName:String, player:Int, col:Int)
		setValue(value, rGetId(entryName), player, col);

	@:pure
	inline public function getValue(entryID:Int, player:Int, col:Int):Float
		return entryValues[hashID(entryID, player, col)];

	var rNextID:Int = 0;
	var rNameToID:StringMap<Int> = new StringMap<Int>();

	inline function rRegister(name:String):Int {
		var id = rNextID++;
		rNameToID.set(name.toLowerCase(), id);
		return id;
	}

	inline function rRegisterAlias(alias:String, dest:String):Int {
		var destID = rGetId(dest);
		rNameToID.set(alias.toLowerCase(), destID);
		return destID;
	}

	inline function rGetId(name:String):Int
		return rNameToID.get(name.toLowerCase());

	inline function hashID(id:Int, col:Int, player:Int):Int
		return id * Modman.MAX_PLAYERS * Modman.MAX_COLS + player * Modman.MAX_COLS + col;

	// Sample for Hold Note
	var holdSamples:Array<MModOutput> = [];
	var holdSamplesLen:Int = 0;

	inline public function getHoldSamples(prop:MProp):Array<MModOutput> {
		resetIO();

		final note = prop.asNote();

		final time = note.time;
		final column = note.lane;
		final player = note.player;
		final sl = Gameplay.instance.strumLines[player];
		final sm = sl.bStrum[column];

		var grain = Gameplay.instance.audio.stepDuration / Constants.HOLD_MOD_GRAIN;
		var len = note.length;

		var segmentCount = Math.floor(len / grain);

		// this wacky stuff basicly makes this allocate just a few segments and then it gets reused
		var outputIdx = 0;
		inline function getOutput() {
			final output = outputIdx < holdSamples.length ? holdSamples[outputIdx] : {
				final _:MModOutput = {};
				holdSamples.push(_);
				_;
			};

			outputIdx++;
			return output;
		}
		holdSamplesLen = 1 + segmentCount + 2;

		// TODO: document/explain dis
		for (segment in 0...holdSamplesLen) {
			final interpTime = time + (grain * (segment - 1));
			final smp = getSampleCommon(Util.calcNoteXPos(column, sl.data.spacing), 0, interpTime, column, sl.bStrum.length, player, len,
				Util.calcNoteYPos(interpTime, Gameplay.instance.audio), getOutput());
		}
		return holdSamples;
	}

	// Sample for Tap note or strum
	inline public function getTapSample(prop:MProp):MModOutput {
		resetIO();

		var sl = null;
		var sm = null;
		var time = 0.;
		var len = 0.;
		var prog = 0.;
		var column = 0;
		var player = 0;

		if (prop.isStrum()) {
			final strum = prop.asStrum();
			column = strum.lane;
			player = strum.player;
			sl = Gameplay.instance.strumLines[player];
			sm = strum;
		} else if (prop.isNote()) {
			final tap = prop.asNote();
			time = tap.time;
			len = tap.length;
			column = tap.lane;
			player = tap.player;
			sl = Gameplay.instance.strumLines[player];
			sm = sl.bStrum[column];
		}

		return getSampleCommon(Util.calcNoteXPos(column, sl.data.spacing) + Constants.NOTE_WIDTH * .5, Constants.NOTE_WIDTH * .5, time, column,
			sl.bStrum.length, player, len, prop.isStrum() ? 0 : Util.calcNoteYPos(time, Gameplay.instance.audio), _modOutput);
	}

	inline private function getSampleCommon(baseX, baseY, time, column, totalColumns, player, length, yDist, output = null) {
		// Setup input
		_modInput.baseX = baseX;
		_modInput.baseY = baseY;

		_modInput.nTime = time;
		_modInput.nLength = length;
		_modInput.nColumn = column;
		_modInput.nPlayer = player;

		_modInput.yDistance = yDist;
		_modInput.sSpeed = Gameplay.instance.chart.speed;

		_modInput.mBPM = Gameplay.instance.audio.bpm;
		_modInput.mTime = Gameplay.instance.audio.getCurrentTime();
		_modInput.mStep = Gameplay.instance.audio.currentDecStep;
		_modInput.mBeat = Gameplay.instance.audio.currentDecBeat;
		_modInput.mBar = Gameplay.instance.audio.currentDecBar;

		_modInput.dTotalColumns = totalColumns;

		var modOutput:MModOutput = null;
		if (output == null) {
			modOutput = {
				x: _modInput.baseX,
				y: _modInput.baseY,
				z: 0,

				sx: 1,
				sy: 1,

				r: 1,
				g: 1,
				b: 1,
				a: 1,

				or: 0,
				og: 0,
				ob: 0,
				oa: 0,

				rx: 0,
				ry: 0,
				rz: 0,

				skx: 0,
				sky: 0
			};
		} else {
			modOutput = output;
			modOutput.x = _modInput.baseX;
			modOutput.y = _modInput.baseY;
			modOutput.z = 0;

			modOutput.sx = 1;
			modOutput.sy = 1;

			modOutput.r = 1;
			modOutput.g = 1;
			modOutput.b = 1;
			modOutput.a = 1;

			modOutput.or = 0;
			modOutput.og = 0;
			modOutput.ob = 0;
			modOutput.oa = 0;

			modOutput.rx = 0;
			modOutput.ry = 0;
			modOutput.rz = 0;

			modOutput.skx = 0;
			modOutput.sky = 0;
		}

		for (mod in modList) {
			var i:Int = 0;
			var fn = mod.fn;
			var entries = mod.__entriesID;

			for (i => entryID in entries) {
				var value = getValue(entryID, player, column);
				__entriesArray[i] = value;
			}

			_modInput.inputs = __entriesArray;
			fn(_modInput, modOutput);
		}

		return modOutput;
	}

	var _modInput:MModInput = {
		inputs: [],
		yDistance: 0,
		nTime: 0,
		nLength: 0,
		nProgress: 0,
		nColumn: 0,
		nPlayer: 0,
		mBPM: 0,
		mTime: 0,
		mStep: 0,
		mBeat: 0,
		mBar: 0,
		sSpeed: 0,
		dTotalColumns: 0,
		baseX: 0,
		baseY: 0
	};

	var _modOutput:MModOutput = {
		x: 0,
		y: 0,
		z: 0,
		r: 0,
		g: 0,
		b: 0,
		a: 0,
		or: 0,
		og: 0,
		ob: 0,
		oa: 0,
		rx: 0,
		ry: 0,
		rz: 0,
		sx: 0,
		sy: 0,
		skx: 0,
		sky: 0
	};

	inline function resetIO() {
		_modInput.inputs = __entriesArray;
		_modInput.yDistance = 0;
		_modInput.nTime = 0;
		_modInput.nLength = 0;
		_modInput.nProgress = 0;
		_modInput.nColumn = 0;
		_modInput.nPlayer = 0;
		_modInput.mBPM = 0;
		_modInput.mTime = 0;
		_modInput.mStep = 0;
		_modInput.mBeat = 0;
		_modInput.mBar = 0;
		_modInput.sSpeed = 1;
		_modInput.dTotalColumns = 0;
		_modInput.baseX = 0;
		_modInput.baseY = 0;

		_modOutput.x = 0;
		_modOutput.y = 0;
		_modOutput.z = 0;

		_modOutput.r = 1;
		_modOutput.g = 1;
		_modOutput.b = 1;
		_modOutput.a = 1;

		_modOutput.or = 0;
		_modOutput.og = 0;
		_modOutput.ob = 0;
		_modOutput.oa = 0;

		_modOutput.rx = 0;
		_modOutput.ry = 0;
		_modOutput.rz = 0;

		_modOutput.sx = 1;
		_modOutput.sy = 1;

		_modOutput.skx = 0;
		_modOutput.sky = 0;
	}
}
