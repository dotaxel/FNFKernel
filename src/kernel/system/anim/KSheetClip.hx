package kernel.system.anim;

class KSheetClip implements IKClip {
	public var framerate:Float;
	public var loop:Bool;
	public var loopPoint:Int = 0;
	public var flipX:Bool = false;
	public var flipY:Bool = false;

	public var length(get, never):Int;

	inline function get_length():Int
		return indices.length;

	var frames:KFrameCollection;
	var indices:Array<Int>;

	public function new(frames:KFrameCollection, indices:Array<Int>, framerate:Float, loop:Bool, flipX:Bool = false, flipY:Bool = false) {
		this.frames = frames;
		this.indices = indices;
		this.framerate = framerate;
		this.loop = loop;
		this.flipX = flipX;
		this.flipY = flipY;
	}

	public function getFrame(index:Int):KFrame
		return frames.frames[indices[index]];
}
