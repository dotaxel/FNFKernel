package kernel.system.anim;

import haxe.ds.StringMap;

typedef KAnimationSet = {
	frames:Array<KFrame>,
	framerate:Float,
	loop:Bool,
	?flipX:Bool,
	?flipY:Bool,
	?loopPoint:Int
};

class KAnimator {
	var animations:StringMap<KAnimationSet> = new StringMap();

    @:redirect(currentAnim == null ? null : currentAnim.frames[currentFrameIdx])
    public var currentFrame:Null<KFrame>;

	public var currentAnim(default, null):Null<KAnimationSet> = null;
	public var currentAnimFrame(default, null):Null<String> = null;
	public var currentFrameIdx(default, null):Int = 0;

	public var finished(default, null):Bool = false;

	var tmr:Float = .0;
	var frameDur:Float = .0;

	public function new() {}

	public function register(name:String, set:KAnimationSet) {
		if (set.frames == null || set.frames.length == 0)
			throw 'animation "$name" has no frames';
		animations.set(name, set);
	}

	public function has(name:String):Bool
		return animations.exists(name);

	public function clear() {
		animations = new StringMap();
		currentAnim = null;
		currentAnimFrame = null;
		currentFrameIdx = 0;
		finished = false;
		tmr = 0;
	}

	public function play(name:String, force:Bool = false):Bool {
		final next = animations.get(name);
		if (next == null) {
			trace('missing animation: $name');
			return false;
		}
		if (!force && next == currentAnim)
			return false;

		currentAnim = next;
		currentAnimFrame = name;
		currentFrameIdx = 0;
		finished = false;
		tmr = 0;
		frameDur = 1 / currentAnim.framerate;

		update(0);
		
		return true;
	}

	public function get(name:String):Null<KAnimationSet>
		return animations.get(name);

	public function update(dt:Float) {
		if (currentAnim == null || finished || dt <= 0)
			return;

		tmr += dt;

		while (tmr >= frameDur && !finished) {
			tmr -= frameDur;
            final last = currentAnim.frames.length - 1;

            if (currentFrameIdx < last)
                currentFrameIdx++;
            else if (currentAnim.loop)
                currentFrameIdx = hxd.Math.iclamp(currentAnim.loopPoint ?? 0, 0, last);
            else
                finished = true;
		}
	}
}
