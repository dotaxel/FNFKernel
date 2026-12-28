package kernel.game.notes.input;

import kernel.system.audio.IClockSource;
import hxd.Key;
import hxd.Event;
import hxd.Window;
import kernel.game.notes.input.IController;

// TODO: Make UnfilledArray (array that its preallocated but safe)
// so we dont make push here
class InputController implements IController {
	public var owner:StrumLine;
	public var clock:IClockSource;

	var queuedInputs:Array<ControllerEvent> = [];
	var inputs:Array<Bool> = [false, false, false, false];

	public function new(owner:StrumLine, clock:IClockSource) {
		this.owner = owner;
		this.clock = clock;

		Window.getInstance().addEventTarget(onEvent);
	}

	inline function getLaneByKey(code:Int):Int {
		return switch (code) {
			case Key.D | Key.LEFT:
				0;
			case Key.F | Key.DOWN:
				1;
			case Key.J | Key.UP:
				2;
			case Key.K | Key.RIGHT:
				3;
			case _:
				-1;
		};
	}

	public function onEvent(e:Event) {
		switch (e.kind) {
			case EKeyDown:
				var lane = getLaneByKey(e.keyCode);

				if (lane != -1 && !inputs[lane]) {
					queuedInputs.push(Press(lane, clock.getCurrentTime()));
					inputs[lane] = true;
				}
			case EKeyUp:
				var lane = getLaneByKey(e.keyCode);

				if (lane != -1) {
					queuedInputs.push(Release(lane, clock.getCurrentTime()));
					inputs[lane] = false;
				}
			case _:
		}
	}

	public function update(time:Float):Void {}

	public function dispose():Void
		Kernel.window.removeEventTarget(onEvent);

	public function pollEvents():Array<ControllerEvent> {
		var _ = queuedInputs;
		queuedInputs = [];
		return _;
	}
}
