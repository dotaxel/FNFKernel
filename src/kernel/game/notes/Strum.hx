package kernel.game.notes;


@:publicFields
class Strum {
	var player:Int;
	var lane:Int;
	var animTmr:Float = 0;
	var holdTmr:Float = 0;

	public function new(lane:Int, player:Int) {
		this.lane = lane;
		this.player = player;
	}
}
