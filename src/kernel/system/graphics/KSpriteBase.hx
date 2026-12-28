package kernel.system.graphics;

import h3d.Vector4;
import h3d.mat.Texture;
import kernel.system.anim.KFrame;
import kernel.system.anim.KAnimator;
import kernel.system.anim.KFrameCollection;
import h2d.col.Bounds as Bounds2;
import h3d.col.Bounds as Bounds3;
import h3d.Vector;
import h2d.Tile;
import h2d.col.Point;
import h3d.Matrix;
import haxe.ds.StringMap;

// TODO: kRotation
@:allow(kernel.system.graphics.K2Sprite)
@:allow(kernel.system.graphics.K3Sprite)
class KSpriteBase implements IKSprite {
	@:emptyGetSet
	public var zIndex:Int;

	@:emptyGetSet
	public var kOffset:Vector;
	@:emptyGetSet
	public var kScale:Vector;
	@:emptyGetSet
	public var kRotation:Vector;
	@:emptyGetSet
	public var kPivot:Vector;
	@:emptyGetSet
	public var kParallax:Vector;
	@:emptyGetSet
	public var kColor:Vector4;

	@:emptyGetSet
	public var width:Float;
	@:emptyGetSet
	public var height:Float;

	@:emptyGetSet
	public var frameWidth:Float;
	@:emptyGetSet
	public var frameHeight:Float;

	@:emptyGetSet
	public var flipX:Bool;
	@:emptyGetSet
	public var flipY:Bool;

	@:emptyGetSet
	public var frames:KFrameCollection;
	@:emptyGetSet
	public var frame:KFrame;

	@:emptyGetSet
	public var animationOffsets:StringMap<Vector>;

	function set_frame(newf) {
		if (newf != null) {
			frameWidth = newf.sourceWidth;
			frameHeight = newf.sourceHeight;
		}

		return this.frame = newf;
	}

	@:emptyGetSet
	public var animator:KAnimator;

	// data for rendering
	var _renderRect:Bounds2 = new Bounds2();
	var _renderOffset:Point = new Point();
	var _renderScale:Point = new Point();
	var _bounds2:Bounds2 = new Bounds2();
	var _bounds3:Bounds3 = new Bounds3();

	public function new() {
		kOffset = new Vector(0, 0);
		kScale = new Vector(1, 1);
		kRotation = new Vector(0, 0, 0);
		kPivot = new Vector(0.5, 0.5);
		kParallax = new Vector(1, 1);
		kColor = new Vector4(1, 1, 1, 1);

		width = -1;
		height = -1;

		frameWidth = -1;
		frameHeight = -1;

		flipX = false;
		flipY = false;

		animator = new KAnimator(this);
	}

	public function loadSolid(color:Int, width:Float, height:Float) @:privateAccess {
		frame = KFrame.fromTexture(Texture.fromColor(color));
		frame.u = frame.v = 0;
		frame.u2 = frame.v2 = 1;

		kScale.x = width;
		kScale.y = height;

		updateHitbox();

		_updateBounds();
	}

	public function loadTexture(tex:Texture) @:privateAccess {
		frame = KFrame.fromTexture(tex);
		frame.u = frame.v = 0;
		frame.u2 = frame.v2 = 1;

		_updateBounds();
	}

	function update(dt:Float) {
		animator.update(dt * Kernel.TIME_SCALE);
		_updateBounds();
	}

	var _mat:Matrix = new Matrix();

	function _render() {
		if (frame == null)
			return;

		final animFlipX = animator.currentAnimation?.flipX ?? false;
		final animFlipY = animator.currentAnimation?.flipY ?? false;
		final fflipX = (frame.xFlip != animFlipX) != flipX;
		final fflipY = (frame.yFlip != animFlipY) != flipY;

		final u = frame.x;
		final v = frame.y;
		final u2 = frame.width;
		final v2 = frame.height;

		_renderRect.x = u;
		_renderRect.y = v;
		_renderRect.width = u2;
		_renderRect.height = v2;

		final px = kPivot.x * frame.sourceWidth;
		final py = kPivot.y * frame.sourceHeight;

		_renderScale.x = kScale.x * (fflipX ? -1 : 1);
		_renderScale.y = kScale.y * (fflipY ? -1 : 1);

		// _bmp.scaleX = sx;
		// _bmp.scaleY = sy;
		// _bmp.x = (frame.dx - px) * sx + px - kOffset.x;
		// _bmp.y = (frame.dy - py) * sy + py + kOffset.y;

		_renderOffset.x = ((frame.dx - px) * _renderScale.x + px) - kOffset.x;
		_renderOffset.y = ((frame.dy - py) * _renderScale.y + py) - kOffset.y;
	}

	function _updateBounds() {
		if (frame == null)
			return;

		width = frameWidth * Math.abs(kScale.x);
		height = frameHeight * Math.abs(kScale.y);

		_bounds2.xMin = 0;
		_bounds2.xMax = frameWidth;
		_bounds2.yMin = 0;
		_bounds2.yMax = frameHeight;

		// _bounds2.xMin = -frame.offsetX / frame.width;
		// _bounds2.xMax = (frame.sourceWidth - frame.offsetX) / frame.width;
		// _bounds2.yMin = -frame.offsetY / frame.height;
		// _bounds2.yMax = (frame.sourceHeight - frame.offsetY) / frame.height;

		// var xMin = -frame.dx / frame.width;
		// var xMax = (frameWidth - frame.dx) / frame.width;
		// var yMin = -frame.dy / frame.height;
		// var yMax = (frameHeight - frame.dy) / frame.height;
		//
		// _bounds3.xMin = xMin;
		// _bounds3.xMax = xMax;
		// _bounds3.yMin = yMin;
		// _bounds3.yMax = yMax;

		_bounds3.xMin = -kOffset.x;
		_bounds3.xMax = -kOffset.x + frameWidth;
		_bounds3.yMin = -kOffset.y;
		_bounds3.yMax = -kOffset.y + frameHeight;

		_bounds3.zMin = 0;
		_bounds3.zMax = 0;
	}

	public function updateHitbox() {
		width = Math.abs(kScale.x) * frameWidth;
		height = Math.abs(kScale.y) * frameHeight;
		centerOffset();
		centerOrigin();
	}

	public function centerOffset() {
		kOffset.set(-0.5 * (width - frameWidth), -0.5 * (height - frameHeight));
	}

	public function centerOrigin()
		kPivot.set(0.5, 0.5);
}
