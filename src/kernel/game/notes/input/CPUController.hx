package kernel.game.notes.input;

import kernel.game.data.KChartData.KNote;
import kernel.system.audio.IClockSource;
import kernel.game.notes.input.IController;

class CPUController implements IController {
	public var owner:StrumLine;
	public var clock:IClockSource;

	var currentHolds:Array<Null<KNote>>;
	var queuedReleases:Array<Null<KNote>>;

	var queuedInputs:Array<ControllerEvent> = [];
	var idx:Int = 0;

	public function new(owner:StrumLine, clock:IClockSource) {
		this.owner = owner;
		this.clock = clock;

		currentHolds = [for (i in 0...owner.bStrum.length) null];
		queuedReleases = [for (i in 0...owner.bStrum.length) null];
	}

	public function update(time:Float):Void {
		final notes = owner.data.notes;

		for (i in 0...currentHolds.length) {
			var laneHold:Null<KNote> = currentHolds[i];

			if (laneHold == null)
				continue;

			if ((laneHold.time + laneHold.length) - clock.getCurrentTime() <= 0) {
				queuedInputs.push(Release(i, clock.getCurrentTime()));
				currentHolds[i] = null;
			}
		}

		for (i in 0...queuedReleases.length) {
			var laneNote:Null<KNote> = queuedReleases[i];

			if (laneNote == null)
				continue;

			if (clock.getCurrentTime() - laneNote.time >= 0.07) {
				queuedInputs.push(Release(i, clock.getCurrentTime()));
				queuedReleases[i] = null;
			}
		}

		while (notes[idx] != null && notes[idx].time - clock.getCurrentTime() <= 0) {
			queuedInputs.push(Press(notes[idx].lane, clock.getCurrentTime()));

			if (notes[idx].length > 0)
				currentHolds[notes[idx].lane] = notes[idx];
			else {
				if (queuedReleases[notes[idx].lane] != null) {
					queuedInputs.push(Release(notes[idx].lane, clock.getCurrentTime()));
					queuedReleases[notes[idx].lane] = null;
				}

				queuedReleases[notes[idx].lane] = notes[idx];
			}

			idx++;
		}
	}

	public function dispose():Void {}

	public function pollEvents():Array<ControllerEvent> {
		var _ = queuedInputs;
		queuedInputs = [];
		return _;
	}
}
