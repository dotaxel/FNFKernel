package kernel.system.anim;

import h2d.Tile;
import h3d.mat.Texture;
import h2d.animate.internal.Timeline;

@:publicFields
class KFrame extends Tile
{
	public function new(tex) {
	      super(tex, 0, 0, 0, 0);
	}

	// var texture:Texture;
	var name:String = "";
	var sourceWidth:Float = 0;
	var sourceHeight:Float = 0;
	var rotated:Bool = false;

	// atlas stuff
	var animateTimeline:Null<Timeline> = null;
	var animateFrameIndex:Int = -1;

	inline function isAnimate():Bool
		return animateTimeline != null;

	public static function fromTexture(tex:Texture) {
		final f = new KFrame(tex);
		f.width = tex.width;
		f.height = tex.height;
		f.sourceWidth = tex.width;
		f.sourceHeight = tex.height;
		return f;
	}

	// var duration:Float;
}
// class KFrame extends Tile {
//	var sourceWidth:Float;
//	var sourceHeight:Float;
//
//	public function new(t, x, y, w, h, dx = 0., dy = 0., u = 0., v = 0., u2 = 1., v2 = 1.) {
//		super(t, x, y, w, h, dx, dy);
//
//		this.u = u;
//		this.v = v;
//		this.u2 = u2;
//		this.v2 = v2;
//
//		sourceWidth = w;
//		sourceHeight = h;
//	}
//
//	public static function fromSparrow(f:KSparrowFrame) {
//		var kf:KFrame = new KFrame(null, f.x, f.y, f.width, f.height, f.dx, f.dy, f.u, f.v, f.u2, f.v2);
//		kf.sourceWidth = f.sourceSize.x;
//		kf.sourceHeight = f.sourceSize.y;
//		return kf;
//	}
// }
