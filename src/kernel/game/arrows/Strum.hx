package kernel.game.arrows;


@:publicFields
class Strum {
	var lane:Int;
	var animTmr:Float = 0;
	var holdTmr:Float = 0;

	public function new(lane:Int) {
		this.lane = lane;
	}
}
