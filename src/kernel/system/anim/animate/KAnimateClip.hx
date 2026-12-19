package kernel.system.anim.animate;

import h2d.animate.internal.Timeline;

@:access(h2d.Tile)
class KAnimateClip implements IKClip {
	public var framerate:Float;
	public var loop:Bool;
	public var loopPoint:Int = 0;
	public var flipX:Bool = false;
	public var flipY:Bool = false;

	public var length(get, never):Int;

	inline function get_length():Int
		return frames.length;

	public var timeline:Timeline;

	var frames:Array<KFrame>;

	public function new(timeline:Timeline, indices:Array<Int>, framerate:Float, loop:Bool, flipX:Bool = false, flipY:Bool = false) {
		this.timeline = timeline;
		this.framerate = framerate;
		this.loop = loop;
		this.flipX = flipX;
		this.flipY = flipY;

		final bounds = timeline.getWholeBounds();

		frames = [
			for (frameInd in indices) {
				final kf = new KFrame(null);

				kf.sourceWidth = bounds.width;
				kf.sourceHeight = bounds.height;
				kf.width = bounds.width;
				kf.height = bounds.height;
				kf.dx = -bounds.x;
				kf.dy = -bounds.y;

				kf.animateTimeline = timeline;
				kf.animateFrameIndex = frameInd;

				kf;
			}
		];
	}

	public function getFrame(index:Int):KFrame
		return frames[index];
}
