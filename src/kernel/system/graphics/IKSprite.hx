package kernel.system.graphics;

import kernel.game.data.KData.KVec2;
import kernel.system.anim.KFrame;
import kernel.system.anim.KAnimator;
import kernel.system.anim.KFrameCollection;
import h3d.Vector4;
import h3d.Vector;
import kernel.system.graphics.shaders.K3SpriteShader;
import haxe.ds.StringMap;

interface IKSprite {
	public var zIndex(get, set):Int;

	public var frame(get, set):KFrame;
	public var frames(get, set):KFrameCollection;

	public var animator(get, set):KAnimator;
	public var animationOffsets(get, set):StringMap<Vector>;

	public var kOffset(get, set):Vector;
	public var kScale(get, set):Vector;
	public var kRotation(get, set):Vector;
	public var kPivot(get, set):Vector;
	public var kParallax(get, set):Vector;

	public var kColor(get, set):Vector4;

	public var width(get, set):Float;
	public var height(get, set):Float;

	public var frameWidth(get, set):Float;
	public var frameHeight(get, set):Float;

	public var flipX(get, set):Bool;
	public var flipY(get, set):Bool;

	public function updateHitbox():Void;
	public function centerOffset():Void;
	public function centerOrigin():Void;
}
