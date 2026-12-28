package kernel.game.notes.input;

import kernel.system.audio.IClockSource;

interface IController {
	public var owner:StrumLine;
	public var clock:IClockSource;

	public function update(time:Float):Void;
	public function dispose():Void;
	public function pollEvents():Array<ControllerEvent>;
}

enum ControllerEvent {
	Press(lane:Int, time:Float);
	Release(lane:Int, time:Float);
}
