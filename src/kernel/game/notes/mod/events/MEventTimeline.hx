package kernel.game.notes.mod.events;

import motion.easing.Linear;
import kernel.game.notes.mod.events.MEvent.MEventKind;
import kernel.game.notes.mod.Modman;
import haxe.ds.IntMap;

@:access(kernel.game.notes.mod.mods.ModProcessor)
@:access(kernel.game.notes.mod.Modman)
class MEventTimeline {
	var eventsPerMod:IntMap<Array<MEvent>>;

	var events:Array<MEvent>;
	var idx:Int;
	var activeEvents:Array<MEvent>;
	var ready = false;

	var modman:Modman;

	public function new(modman:Modman) {
		this.modman = modman;

		events = [];
		activeEvents = [];
		idx = 0;
		eventsPerMod = new IntMap<Array<MEvent>>();
	}

	public function update(beat:Float) {
		if (!ready)
			return;

		while (idx <= events.length - 1 && events[idx].beat <= beat) {
			final ev = events[idx];
			activeEvents.push(ev);

			ev.active = true;

			idx++;
		}

		var i = 0;
		while (i <= activeEvents.length - 1) {
			final ev = activeEvents[i];
			final eEndBeat = ev.beat + ev.length;

			 if (ev.last != null)
				ev.last.active = false;

			switch (ev.kind) {
				case SET:
					modman.mods.setValue(ev.value, ev.mod, ev.player, ev.column);
				case EASE:
					var progress = hxd.Math.clamp((beat - ev.beat) / (eEndBeat - ev.beat), 0, 1);
					var interp = ev.easeFn(progress);
					var lastV = lastValue(ev);
					var newV = hxd.Math.lerp(lastV, ev.value, interp);

					modman.mods.setValue(newV, ev.mod, ev.player, ev.column);
				case ACC:
				      var lastV = lastValue(ev);
					modman.mods.setValue(lastV + ev.value, ev.mod, ev.player, ev.column);
				case ADD:
					var progress = hxd.Math.clamp((beat - ev.beat) / (eEndBeat - ev.beat), 0, 1);
					var interp = ev.easeFn(progress);
					var lastV = lastValue(ev);
					var newV = hxd.Math.lerp(lastV, lastV + ev.value, interp);

					modman.mods.setValue(newV, ev.mod, ev.player, ev.column);
				default:
			}
			if (beat >= eEndBeat || !ev.active)
				activeEvents.remove(ev);
			else
				i++;
		}
	}

	inline function lastValue(ev:MEvent)
	{
		if (ev.last != null)
		      return ev.last.easeFn != null ? ev.last.value * ev.last.easeFn(1) : ev.last.value;
		else
		      return ev.lastV = modman.mods.getValue(ev.mod, ev.player, ev.column);
	}

	public function pre() {}

	public function post() {
		events.sort((a, b) -> a.beat < b.beat ? -1 : a.beat > b.beat ? 1 : 0);

		for (list in eventsPerMod)
			list.sort((a, b) -> a.beat < b.beat ? -1 : a.beat > b.beat ? 1 : 0);

		for (list in eventsPerMod) {
			for (i in 0...list.length) {
				var lastEvent = i > 0 ? list[i - 1] : null;
				var curEvent = list[i];

				if (lastEvent != null) {
					lastEvent.next = curEvent;
					curEvent.last = lastEvent;
				}
			}
		}

		ready = true;
	}

	public function eSet(beat:Float, mod:String, value:Float, player:Int = -1, column:Int = -1) {
		final mID = modman.mods.rGetId(mod);

		var ev:MEvent = {
			kind: MEventKind.SET,

			beat: beat,
			column: column,
			player: player,

			mod: mID,
			value: value
		};
		_addEvent(ev);
	}

	public function eEase(beat:Float, length:Float, mod:String, value:Float, ?easeFn:Null<Float->Float>, player:Int = -1, column:Int = -1) {
		final mID = modman.mods.rGetId(mod);

		var ev:MEvent = {
			kind: MEventKind.EASE,

			beat: beat,
			length: length,
			easeFn: easeFn ?? Linear.easeNone.calculate,
			column: column,
			player: player,

			mod: mID,
			value: value
		};
		_addEvent(ev);
	}

	inline function _addEvent(ev:MEvent) {
		if (ev.player == -1) {
			for (pn in 0...modman.strumLines.length)
				_addEvent({
					kind: ev.kind,

					beat: ev.beat,
					length: ev.length,
					easeFn: ev.easeFn,

					column: ev.column,
					player: pn,

					mod: ev.mod,
					value: ev.value,
				});
			return;
		}
		if (ev.column == -1) {
			for (col in 0...modman.strumLines[ev.player].bStrum.length)
				_addEvent({
					kind: ev.kind,

					beat: ev.beat,
					length: ev.length,
					easeFn: ev.easeFn,

					column: col,
					player: ev.player,

					mod: ev.mod,
					value: ev.value,
				});
			return;
		}

		var modId = modman.mods.hashID(ev.mod, ev.column, ev.player);
		var eventArray = eventsPerMod.get(modId);

		if (eventArray == null)
			eventsPerMod.set(modId, eventArray = []);

		// if (eventArray.length >= 1) {
		//	final last = eventArray[eventArray.length - 1];
		//	ev.last = last;
		//	last.next = ev;
		// }

		ev.active = false;

		eventArray.push(ev);
		events.push(ev);
	}
}
