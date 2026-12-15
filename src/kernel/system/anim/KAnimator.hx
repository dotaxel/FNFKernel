package kernel.system.anim;

import haxe.ds.ArraySort;
import haxe.ds.StringMap;
import kernel.system.interfaces.IKSprite;

using StringTools;

typedef KAnimationSet = {
	frames:Array<Int>,
	framerate:Float,
	loop:Bool,
	?flipX:Bool,
	?flipY:Bool,
	?loopPoint:Int
};

class KAnimator {
	public var parent:IKSprite;

	public var animations:StringMap<KAnimationSet> = new StringMap();

	public var currentFrame(default, set):Int;

	inline function set_currentFrame(v) {
		parent.frame = parent.frames.frames[currentAnimation.frames[this.currentFrame = v]];
		return v;
	}

	public var currentAnimation(default, null):Null<KAnimationSet> = null;
	public var currentAnimFrame(default, null):Null<String> = null;

	public var finished(default, null):Bool = false;

	var tmr:Float = .0;
	var frameDur:Float = .0;

	public function new(parent) {
		this.parent = parent;
	}

	private function _register(name:String, set:KAnimationSet) {
		if (set.frames == null || set.frames.length == 0) {
			trace('animation "$name" has no frames');
			return;
		}
		animations.set(name, set);
	}

	public function registerByPrefix(name:String, prefix:String, framerate:Int = 24, loop:Bool = true, flipX:Bool = false, flipY:Bool = false) {
		var frames = getIndicesByPrefix(prefix);
		_register(name, {
			frames: frames,
			framerate: framerate,
			loop: loop,
			flipX: flipX,
			flipY: flipY
		});
	}

	public function has(name:String):Bool
		return animations.exists(name);

	public function clear() {
		animations = new StringMap();
		currentAnimation = null;
		currentAnimFrame = null;
		currentFrame = 0;
		finished = false;
		tmr = 0;
	}

	public function play(name:String, force:Bool = true):Bool {
		final next = animations.get(name);

		if (next == null) {
			trace('missing animation: $name');
			return false;
		}
		if (!force && next == currentAnimation)
			return false;

		currentAnimation = next;
		currentAnimFrame = name;
		currentFrame = 0;
		finished = false;
		tmr = 0;
		frameDur = 1 / currentAnimation.framerate;

		return true;
	}

	public function get(name:String):Null<KAnimationSet>
		return animations.get(name);

	public function update(dt:Float) {
		if (currentAnimation == null || finished || dt <= 0)
			return;

		tmr += dt;

		while (tmr >= frameDur && !finished) {
			tmr -= frameDur;
			final last = currentAnimation.frames.length - 1;

			if (currentFrame < last)
				currentFrame++;
			else if (currentAnimation.loop)
				currentFrame = hxd.Math.iclamp(currentAnimation.loopPoint ?? 0, 0, last);
			else
				finished = true;
		}
	}

	public function getIndicesByPrefix(prefix:String):Array<Int> {
		// var cached = prefixCache.get(prefix);
		// if (cached != null)
		//	return cached;

		var found:Array<KFrame> = [];
		for (frame in parent.frames.frames) {
			if (frame.name != null && frame.name.startsWith(prefix))
				found.push(frame);
		}

		if (found.length > 0) {
			final name = found[0].name;
			final postIndex = name.indexOf(".", prefix.length);
			final suffixLength = name.length - (postIndex == -1 ? name.length : postIndex);
			final prefixLength = prefix.length;

			ArraySort.sort(found, (a, b) -> sortOrder(a.name, prefixLength, suffixLength) - sortOrder(b.name, prefixLength, suffixLength));
		}

		var indices = [];

		for (frame in found) {
			indices.push(getFrameIndex(frame));
		}

		// prefixCache.set(prefix, found);
		return indices;
	}

	public inline function getFrameIndex(frame:KFrame):Int {
		return parent.frames.frames.indexOf(frame);
	}

	static inline function sortOrder(name:String, prefixLength:Int, suffixLength:Int):Int {
		final num:Null<Int> = Std.parseInt(name.substring(prefixLength, name.length - suffixLength));
		return if (num == null) 0 else (num > 0) ? num : -num;
	}
}
