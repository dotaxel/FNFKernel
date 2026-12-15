package kernel.system.graphics;

import h3d.Vector4;
import h2d.BlendMode;
import h2d.Bitmap;
import h2d.Object;
import h2d.Tile;
import h2d.col.Bounds;
import h3d.Vector;
import kernel.impl.KSparrow;
import kernel.system.anim.KFrame;
import kernel.system.anim.KAnimator;
import kernel.system.interfaces.IKSprite;
import h3d.mat.Texture;
import h2d.animate.AnimateJson.AnimationJson;
import h2d.animate.AnimateLibrary;
import h2d.animate.Animate;

// i have to design this better..
// i want this to be like able to do shit like multisparrow or even multiatlas so
// i have to think this
// though, for now this is enough
@:access(kernel.system.anim.KFrame)
class KSprite extends Object {
	public var kOffset:Vector = new Vector();
	public var kScale:Vector = new Vector(1, 1);
	public var kPivot:Vector = new Vector(0.5, 0.5);
	public var kParallax:Vector = new Vector(1, 1);

	@:reference(_bmp.color)
	public var kColor:Vector4;

	public var kWidth:Float;
	public var kHeight:Float;

	public var kFrameWidth:Float;
	public var kFrameHeight:Float;

	public var flipX:Bool = false;
	public var flipY:Bool = false;

	public var animator(default, null):KAnimator;

	var sparrow:Null<KSparrow> = null;

	var animateAtlas:Null<Animate> = null;
	var animateAtlasTarget:Null<Texture> = null;
	var animateAtlasTile:Null<Tile> = null;

	var frame:Null<KFrame> = null;
	var baseTile:Tile;
	var _bmp:Bitmap;
	final _bounds = new Bounds();

	public function new(?texture:Texture) {
		super(null);

		_bmp = new Bitmap(null, this);

		animator = new KAnimator();

		if (texture != null)
			loadTexture(texture);
	}

	public function loadTexture(tex:Texture) {
		sparrow = null;
		baseTile = Tile.fromTexture(tex);

		animator.clear();
		animator.register("default", {
			frames: [new KFrame(tex, 0, 0, tex.width, tex.height)],
			framerate: 1,
			loop: true
		});
		animator.play("default");

		updateInternal(0);
	}

	public function loadSparrow(s:KSparrow) {
		sparrow = s;
		baseTile = Tile.fromTexture(s.tex);

		animator.clear();
		frame = null;

		updateInternal(0);
	}

	public function loadAtlas(animate:Animate) {
	      animateAtlas = animate;

		final maxSize = Util.getAnimateAtlasMaxSize(a.library);
		animateAtlasTarget = new Texture(maxSize.x, maxSize.y, [Target]);

		baseTile = Tile.fromTexture(animateAtlasTarget);

		animator.clear();
		frame = null;

		updateInternal(0);
	}

	// ANIMATE ATLAS FUNCTIONS
	public function addAnimationBySymbol(name:String, symbol:String) {
		if (animateAtlas == null)
			throw "sprite doesnt have an animate atlas";

		animateAtlas.addAnimBySymbol(name, symbol);
	}

	// SPARROW FUNCTIONS
	public function addAnimation(name:String, prefix:String, framerate:Int = 24, loop:Bool = true, flipX:Bool = false, flipY:Bool = false):Bool {
		if (sparrow == null)
			throw "sprite doesnt have an sparrow";

		final src = sparrow.getByPrefix(prefix);
		if (src.length == 0) {
			trace('unknown anim prefix: $prefix');
			return false;
		}

		animator.register(name, {
			frames: [for (f in src) KFrame.fromSparrow(f)],
			framerate: framerate,
			loop: loop,
			flipX: flipX,
			flipY: flipY
		});
		return true;
	}

	public function play(name:String, force:Bool = false):Bool {
		final f = animator.play(name, force);
		updateInternal(0);
		return f;
	}

	override function sync(ctx:h2d.RenderContext) {
		updateInternal(Util.getDeltaTime());

		super.sync(ctx);
	}

	function _updateAnimate(dt:Float)
	{

	}

	function updateInternal(dt:Float) {
		animator.update(dt * Kernel.TIME_SCALE);
		frame = animator.currentFrame;

		if (frame == null)
			return;

		final animFlipX = animator.currentAnim?.flipX ?? false;
		final animFlipY = animator.currentAnim?.flipY ?? false;
		final fflipX = (frame.xFlip != animFlipX) != flipX;
		final fflipY = (frame.yFlip != animFlipY) != flipY;

		final fx = Math.round(frame.u * baseTile.width);
		final fy = Math.round(frame.v * baseTile.height);
		_bmp.tile = baseTile.sub(fx, fy, frame.width, frame.height);

		final px = kPivot.x * frame.sourceWidth;
		final py = kPivot.y * frame.sourceHeight;

		final sx = kScale.x * (fflipX ? -1 : 1);
		final sy = kScale.y * (fflipY ? -1 : 1);

		_bmp.scaleX = sx;
		_bmp.scaleY = sy;
		_bmp.x = (frame.dx - px) * sx + px - kOffset.x;
		_bmp.y = (frame.dy - py) * sy + py + kOffset.y;

		updateBounds();
	}

	public function updateBounds() {
		kFrameWidth = frame.sourceWidth;
		kFrameHeight = frame.sourceHeight;

		kWidth = kFrameWidth * Math.abs(kScale.x);
		kHeight = kFrameHeight * Math.abs(kScale.y);

		_bounds.xMin = -frame.dx;
		_bounds.xMax = kFrameWidth - frame.dx;
		_bounds.yMin = -frame.dy;
		_bounds.yMax = kFrameHeight - frame.dy;
	}

	public function centerOffset() {
		kOffset.set(-0.5 * (kWidth - kFrameWidth), -0.5 * (kHeight - kFrameHeight));
	}

	public function getLocalBounds():Bounds
		return _bounds;
}
