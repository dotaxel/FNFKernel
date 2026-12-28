package kernel.system.anim;

import kernel.system.anim.animate.KAnimateClip;
import kernel.system.anim.animate.KAnimateFrames;
import haxe.ds.ArraySort;
import haxe.ds.StringMap;
import h2d.animate.internal.Timeline;
import kernel.system.graphics.IKSprite;

using StringTools;

class KAnimator {
	public var parent:IKSprite;

	public var animations:StringMap<IKClip> = new StringMap();

	public var currentFrame(default, set):Int;

	inline function set_currentFrame(v) {
		parent.frame = currentAnimation.getFrame(this.currentFrame = v);
		return v;
	}

	public var currentAnimation(default, null):Null<IKClip> = null;
	public var currentAnimFrame(default, null):Null<String> = null;

	public var finished(default, null):Bool = false;

	var tmr:Float = .0;
	var frameDur:Float = .0;

	public function new(parent) {
		this.parent = parent;
	}

	private function _register(name:String, clip:IKClip) {
		if (clip == null || clip.length == 0) {
			trace('animation "$name" has no frames');
			return;
		}
		animations.set(name, clip);
	}

	public function registerRaw(name:String, indices:Array<Int>, framerate:Int = 24, loop:Bool = true, flipX:Bool = false, flipY:Bool = false) {
		_register(name, new KSheetClip(parent.frames, indices, framerate, loop, flipX, flipY));
	}

	public function registerByPrefix(name:String, prefix:String, framerate:Int = 24, loop:Bool = true, flipX:Bool = false, flipY:Bool = false) {
		var indices = getIndicesByPrefix(prefix);
		_register(name, new KSheetClip(parent.frames, indices, framerate, loop, flipX, flipY));
	}

	public function registerByIndices(name:String, prefix:String, indices:Array<Int>, framerate:Int = 24, loop:Bool = true, flipX:Bool = false,
			flipY:Bool = false) {
		var found = [];

		for (index in indices) {
			final indexToAdd = findSpriteFrame(prefix, index, "");
			if (indexToAdd != -1)
				found.push(indexToAdd);
		}

		_register(name, new KSheetClip(parent.frames, found, framerate, loop, flipX, flipY));
	}

	public function registerBySymbol(name:String, symbolName:String, ?framerate:Float, loop:Bool = true, flipX:Bool = false, flipY:Bool = false,
			?indices:Array<Int>) {
		var frames:KAnimateFrames;
		if (parent.frames is KAnimateFrames) {
			frames = cast parent.frames;
		} else {
			throw 'cannot register label "$name": frames are not animate atlas';
			return null;
		}

		final symbol = frames.getSymbol(symbolName);
		if (symbol == null) {
			trace('symbol not found: "$symbolName"');
			return;
		}

		final timeline = symbol.timeline;

		var animIndices = [for (i in 0...timeline.frameCount) i];

		if (indices != null && indices.length > 0) {
			animIndices = [];
			for (i in indices) {
				if (i >= 0 && i < timeline.frameCount) {
					animIndices.push(i);
				} else {
					trace('animation $name: indices out of bounds');
					continue;
				}
			}
		}

		if (animIndices.length == 0) {
			throw 'animation $name: indices are empty';
			return;
		}

		_register(name, new KAnimateClip(timeline, animIndices, framerate ?? (frames.getTimeline()?.parent.frameRate ?? 24), loop, flipX, flipY));
	}

	public function registerByLabel(name:String, label:String, indices:Array<Int>, ?framerate:Float, loop:Bool = true, flipX:Bool = false, flipY:Bool = false,
			?timeline:Timeline,) {
		var frames:KAnimateFrames;
		if (parent.frames is KAnimateFrames) {
			frames = cast parent.frames;
		} else {
			throw 'cannot register label "$name": frames are not animate atlas';
			return null;
		}

		var usedTimeline = timeline ?? frames.getTimeline();
		if (usedTimeline == null) {
			trace('no main timeline found to register "$name" from');
			return;
		}

		var found = usedTimeline.findFrameLabelIndices(label);

		if (found.length == 0) {
		      for (lib in frames.libraries)
			{
			      found = lib.timeline.findFrameLabelIndices(label);

				if (found.length == 0)
				      continue;

				usedTimeline = lib.timeline;
				break;
			}
		}

		// were fucked then lo
		if (found.length == 0) {
			trace('no frames found with label "$label" in the timeline(s)');
			return;
		}

		var animIndices = found;

		if (indices != null && indices.length > 0) {
			animIndices = [];
			for (i in indices) {
				if (i >= 0 && i < found.length) {
					animIndices.push(found[i]);
				} else {
					trace('animation $name: indices out of bounds');
					continue;
				}
			}
		}
		if (animIndices.length == 0) {
			throw 'animation $name: indices are empty';
			return;
		}

		_register(name, new KAnimateClip(usedTimeline, animIndices, framerate ?? (usedTimeline.parent.frameRate ?? 24), loop, flipX, flipY));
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

	public function get(name:String):Null<IKClip>
		return animations.get(name);

	public function update(dt:Float) {
		if (currentAnimation == null || finished || dt <= 0)
			return;

		tmr += dt;

		while (tmr >= frameDur && !finished) {
			tmr -= frameDur;
			final last = currentAnimation.length - 1;

			if (currentFrame < last)
				currentFrame++;
			else if (currentAnimation.loop)
				currentFrame = hxd.Math.iclamp(currentAnimation.loopPoint, 0, last);
			else
				finished = true;
		}
	}

	function findSpriteFrame(prefix:String, index:Int, postfix:String):Int {
		final frames = parent.frames.frames;
		for (i in 0...frames.length) {
			final frame = frames[i];
			final name = frame.name;
			if (name.startsWith(prefix) && name.endsWith(postfix)) {
				final frameIndex:Null<Int> = Std.parseInt(name.substring(prefix.length, name.length - postfix.length));
				if (frameIndex == index)
					return i;
			}
		}

		return -1;
	}

	public function getIndicesByPrefix(prefix:String):Array<Int> {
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
