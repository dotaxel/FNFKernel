package kernel.system.anim;

import haxe.xml.Access;
import hxd.res.Any;
import h3d.mat.Texture;
import haxe.ds.StringMap;
import h2d.Tile;

@:access(kernel.system.anim.KFrame)
class KFrameCollection {
	public var frames:Array<KFrame>;
	public var byName:StringMap<KFrame>;

	public function new() {
		frames = [];
		byName = new StringMap<KFrame>();
	}

	public function addEmptyFrame(width:Float, height:Float):KFrame {
		final frame = new KFrame(Texture.fromColor(0xFF00FF));
		frame.width = width;
		frame.height = height;
		frame.sourceWidth = width;
		frame.sourceHeight = height;
		frame.u = frame.v = 0;
		frame.u2 = frame.v2 = 1;
		addFrame(frame);
		return frame;
	}

	public function addFrameFromRect(tex:Texture, name:String, x:Float, y:Float, width:Float, height:Float) {
		final frame = new KFrame(tex);
		frame.name = name;
		frame.x = x;
		frame.y = y;
		frame.width = width;
		frame.height = height;
		frame.sourceWidth = width;
		frame.sourceHeight = height;
		frame.rotated = false;
		return addFrame(frame);
	}

	public function exists(name:String):Bool
		return byName.exists(name);

	public function getByName(name:String):Null<KFrame>
		return byName.get(name);

	public function getByIndex(index:Int):Null<KFrame>
		return index < frames.length ? frames[index] : null;

	function addFrame(frame:KFrame) {
		final tw = frame.innerTex.width;
		final th = frame.innerTex.height;

		frame.u = frame.x / tw;
		frame.v = frame.y / th;
		frame.u2 = (frame.x + frame.width) / tw;
		frame.v2 = (frame.y + frame.height) / th;

		byName.set(frame.name, frame);
		frames.push(frame);
		return frame;
	}
}
