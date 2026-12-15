package kernel.system.graphics;

import h3d.Vector4;
import h3d.mat.Texture;
import kernel.system.anim.KFrame;
import kernel.system.anim.KAnimator;
import kernel.system.anim.KFrameCollection;
import kernel.system.interfaces.IKSprite;
import h2d.col.Bounds as Bounds2;
import h3d.col.Bounds as Bounds3;
import h3d.Vector;
import h2d.Tile;
import h2d.col.Point;

@:allow(kernel.system.graphics.K2Sprite)
@:allow(kernel.system.graphics.K3Sprite)
class KSpriteBase implements IKSprite {
	@:fuckYouHaxe
	public var kOffset:Vector;
	@:fuckYouHaxe
	public var kScale:Vector;
	@:fuckYouHaxe
	public var kRotation:Vector;
	@:fuckYouHaxe
	public var kPivot:Vector;
	@:fuckYouHaxe
	public var kParallax:Vector;
	@:fuckYouHaxe
	public var kColor:Vector4;

	@:fuckYouHaxe
	public var width:Float;
	@:fuckYouHaxe
	public var height:Float;

	@:fuckYouHaxe
	public var frameWidth:Float;
	@:fuckYouHaxe
	public var frameHeight:Float;

	@:fuckYouHaxe
	public var flipX:Bool;
	@:fuckYouHaxe
	public var flipY:Bool;

	@:fuckYouHaxe
	public var frames:KFrameCollection;
	@:fuckYouHaxe
	public var frame:KFrame;

	function set_frame(newf)
	{
      	frameWidth = newf.sourceWidth;
      	frameHeight = newf.sourceHeight;
	      return this.frame = newf;
	}

	@:fuckYouHaxe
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

	function _render() {
		if (frame == null)
			return;

		final animFlipX = animator.currentAnimation?.flipX ?? false;
		final animFlipY = animator.currentAnimation?.flipY ?? false;
		final fflipX = (frame.xFlip != animFlipX) != flipX;
		final fflipY = (frame.yFlip != animFlipY) != flipY;

		_renderRect.x = frame.x;
		_renderRect.y = frame.y;
		_renderRect.width = frame.width;
		_renderRect.height = frame.height;

		final px = kPivot.x * frame.sourceWidth;
		final py = kPivot.y * frame.sourceHeight;

		_renderScale.x = kScale.x * (fflipX ? -1 : 1);
		_renderScale.y = kScale.y * (fflipY ? -1 : 1);

		// _bmp.scaleX = sx;
		// _bmp.scaleY = sy;
		// _bmp.x = (frame.dx - px) * sx + px - kOffset.x;
		// _bmp.y = (frame.dy - py) * sy + py + kOffset.y;

		_renderOffset.x = (frame.dx - px) * _renderScale.x + px - kOffset.x;
		_renderOffset.y = (frame.dy - py) * _renderScale.y + py + kOffset.y;
	}

	function _updateBounds() {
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

		_bounds3.xMin = -frame.dx / frame.width;
		_bounds3.xMax = (frameWidth - frame.dx) / frame.width;

		_bounds3.yMin = -frame.dy / frame.height;
		_bounds3.yMax = (frameHeight - frame.dy) / frame.height;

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
