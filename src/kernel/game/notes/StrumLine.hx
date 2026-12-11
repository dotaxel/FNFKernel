package kernel.game.notes;

import emitter.signals.SignalType;
import emitter.Emitter;
import h3d.scene.Mesh;
import kernel.game.notes.skin.NoteSkin;
import kernel.game.notes.components.StrumLineRenderer;
import h3d.Vector4;
import kernel.scenes.Gameplay;
import kernel.system.audio.Playback;
import haxe.iterators.ArrayKeyValueIterator;
import haxe.iterators.ArrayIterator;
import haxe.ds.Vector;
import h2d.Drawable;
import hxd.Timer;
import h3d.scene.RenderContext;
import h2d.Tile;
import hxd.FloatBuffer;
import h3d.Buffer;
import h2d.SpriteBatch;
import kernel.system.fmt.ChartFmt;
import kernel.game.notes.input.IController;
import kernel.system.audio.IClockSource;
import h3d.scene.Object;
import h3d.scene.Object as Object3D;

@:forward(iterator, keyValueIterator, length)
abstract LaneBufferElem<T:Any>(Array<Null<T>>) from Array<Null<T>> to Array<Null<T>> {
	public function new(laneCount:Int) {
		this = [for (i in 0...laneCount) null];
	}

	@:arrayAccess
	public function get(i:Int):T
		return this[i];

	@:arrayAccess
	public function set(i:Int, v:T):T
		return this[i] = v;
}

class StrumLine extends Object {
	public static inline final SIGNAL:SignalType1<Float->Void, Float> = "strumline_signal";

	public var data:KStrumLine;
	@:redirect(data.role)
	public var role:KStrumLineRole;

	public var singers:Array<Character>;

	public var bStrum:LaneBufferElem<Strum>;
	public var bNotes:LaneBufferElem<Array<Note>>;
	public var bActiveHold:LaneBufferElem<Note>;
	public var bNextUnjudgedPtr:LaneBufferElem<Int>;

	public var controller:Null<IController>;
	public var clock:IClockSource;

	public var noteSkin:NoteSkin;

	public var playerId:Int;

	public var onNoteHit:Emitter;
	public var onNoteMiss:Emitter;
	public var onHoldFrame:Emitter;
	public var onHoldIncomplete:Emitter;

	var renderer:StrumLineRenderer;

	public function new(data:KStrumLine, playerId:Int, clock:IClockSource, singers:Array<Character>, ?controller:Null<IController>) {
		super(null);

		this.data = data;
		this.playerId = playerId;
		this.controller = controller;
		this.clock = clock;
		this.singers = singers;

		setupLaneBuffers();
		setupRendering();

		onNoteHit = new Emitter();
		onNoteMiss = new Emitter();
		onHoldFrame = new Emitter();
		onHoldIncomplete = new Emitter();
	}

	override function sync(ctx) {
		final dt = Util.getDeltaTime();

		controller.update(dt);

		// recieve input events
		var events = controller.pollEvents();

		for (event in events) {
			switch (event) {
				case Press(lane, time):
					onPress(lane, time);
				case Release(lane, time):
					onRelease(lane, time);
			}
		}

		for (hold in bActiveHold)
			if (hold != null) {
				hold.holdProgress = Math.max(0, clock.getCurrentTime() - hold.time);

				bStrum[hold.lane].animTmr = 1;
				_onHoldFrame(hold.holdProgress, hold.lane);
			}

		for (i in 0...bStrum.length) {
			var value = bStrum[i].animTmr;

			if (value > 0)
				value = Math.max(0, value - STRUM_DECAY * dt);
			else if (value < 0)
				value = Math.min(0, value + STRUM_DECAY * dt);

			bStrum[i].animTmr = value;
		}

		sweep(clock.getCurrentTime());

		super.sync(ctx);
	}

	public function forEachSinger(fn:Character->Void) {
		if (singers.length == 0)
			return;

		if (singers.length == 1) {
			fn(singers[0]);
			return;
		}

		for (_ in singers)
			fn(_);
	}

	function setupRendering() {
		noteSkin = NoteSkin.registry.fetchByID("funkin");
		noteSkin.setup();

		renderer = new StrumLineRenderer(this);
		addChild(renderer);
	}

	function setupLaneBuffers():Void {
		var laneCount = 4;

		bNotes = new LaneBufferElem<Array<Note>>(laneCount);
		bStrum = new LaneBufferElem<Strum>(laneCount);
		bActiveHold = new LaneBufferElem<Note>(laneCount);
		bNextUnjudgedPtr = new LaneBufferElem<Int>(laneCount);

		for (lane in 0...laneCount) {
			bNotes[lane] = [];
			bStrum[lane] = new Strum(lane, playerId);
			bNextUnjudgedPtr[lane] = 0;
		}

		for (kNote in data.notes) {
			var note:Note = {
				time: kNote.time,
				length: kNote.length > 0 ? Math.max(Gameplay.instance.audio.stepDuration, kNote.length - Gameplay.instance.audio.stepDuration) : 0,
				lane: kNote.lane,
				player: playerId,
				state: Upcoming,
				hit: false,
				missed: false,
			};

			bNotes[kNote.lane].push(note);
		}

		for (lane in 0...bNotes.length)
			bNotes[lane].sort((a, b) -> Std.int(a.time - b.time));
	}

	function sweep(time:Float):Void {
		for (lane in 0...bStrum.length) {
			var queue = bNotes[lane];

			while (bNextUnjudgedPtr[lane] < queue.length) {
				var note = queue[bNextUnjudgedPtr[lane]];
				if (time - note.time <= W_MISS)
					break;
				note.state = Missed;

				_onMiss(time - note.time, lane);

				bNextUnjudgedPtr[lane]++;
			}

			var held = bActiveHold[lane];

			if (held != null) {
				if (time - held.endTime > 0) {
					held.state = Done;
					bActiveHold[lane] = null;
				}
			}
		}
	}

	function onPress(lane:Int, time:Float):Void {
		if (bActiveHold[lane] != null)
			return;

		var idx = bNextUnjudgedPtr[lane];
		var queue = bNotes[lane];

		// no more notes so ghost tap
		if (idx >= queue.length) {
			bStrum[lane].animTmr = -1;

			return;
		}

		var note = queue[idx];
		var delta = time - note.time;

		// too early, ghost tap
		if (delta < -W_MISS) {
			bStrum[lane].animTmr = -1;
			return;
		}

		if (note.length > 0) {
			note.state = Holding;
			bActiveHold[lane] = note;

			bNextUnjudgedPtr[lane]++;
		} else {
			note.state = Done;

			bNextUnjudgedPtr[lane]++;
		}

		_onHit(delta, lane);

		bStrum[lane].animTmr = 1;
		bStrum[lane].holdTmr = 0;
	}

	function onRelease(lane:Int, time:Float):Void {
		var note = bActiveHold[lane];

		if (note == null)
			return;

		if (note.length > 0) {
			var delta = time - note.endTime;

			note.state = (delta < -W_RELEASE) ? Uncompleted : Done;

			if (note.state == Uncompleted)
				_onHoldIncomplete(note.length - note.holdProgress, lane);

			bActiveHold[lane] = null;
		} else {
			note.state = Done;
		}
	}

	function _onHit(ms:Float, lane:Int) {
		forEachSinger((char) -> {
			char.playDirection(lane);
		});
		onNoteHit.emit(SIGNAL, ms);
	}

	function _onMiss(ms:Float, lane:Int) {
		forEachSinger(char -> {
			char.playMissedDirection(lane);
		});

		onNoteMiss.emit(SIGNAL, ms);
	}

	function _onHoldFrame(prog:Float, lane:Int) {
		forEachSinger((char) -> {
			char.playDirection(lane);
		});
		onHoldFrame.emit(SIGNAL, prog);
	}

	function _onHoldIncomplete(remain:Float, lane:Int) {
		forEachSinger(char -> {
			char.playMissedDirection(lane);
		});
		onHoldIncomplete.emit(SIGNAL, remain);
	}

	static inline var STRUM_DECAY:Float = 9;

	static inline var W_MARV = 0.016;
	static inline var W_PERF = 0.034;
	static inline var W_GREAT = 0.067;
	static inline var W_GOOD = 0.097;
	static inline var W_BAD = 0.127;
	static inline var W_MISS = 0.151;
	static inline var W_RELEASE = 0.100;
}

//
