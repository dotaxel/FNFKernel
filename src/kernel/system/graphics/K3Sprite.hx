package kernel.system.graphics;

import h3d.col.Bounds;
import h2d.BlendMode;
import h3d.Matrix;
import h3d.Vector;
import h3d.Vector4;
import h3d.col.Point;
import h3d.mat.Material;
import h3d.mat.Texture;
import h3d.prim.Quads;
import h3d.prim.UV;
import h3d.scene.Mesh;
import kernel.impl.KSparrow;
import kernel.system.anim.KFrame;
import kernel.system.anim.KAnimator;
import kernel.system.graphics.shaders.K3SpriteShader;
import kernel.system.interfaces.IKSprite;

// TODO: make a proper getBounds
// with this we will kinda need width and height
// a similar method to updateHitbox.. and so
@:access(kernel.system.anim.KFrame)
class K3Sprite extends Mesh {
	public var kOffset:Vector = new Vector();
	public var kScale:Vector = new Vector(1, 1);
	public var kPivot:Vector = new Vector(0.5, 0.5);
	public var kParallax:Vector = new Vector(1, 1);

	public var kWidth:Float;
	public var kHeight:Float;

	public var flipX:Bool = false;
	public var flipY:Bool = false;

	public var shader(default, null):K3SpriteShader;
	public var animator(default, null):KAnimator;

	var sparrow:Null<KSparrow> = null;
	var frame:Null<KFrame> = null;
	var tr = new Matrix();
	var quad:K3SpriteQuad;

	public function new(?texture:Texture) {
		final quads = new K3SpriteQuad();

		final sh = new K3SpriteShader();
		final mat = Material.create(texture ?? Texture.fromColor(0xFFFFFF, 1.));
		
		mat.mainPass.addShader(sh);
		mat.blendMode = BlendMode.Alpha;

		mat.mainPass.depth(false, LessEqual);
		mat.mainPass.culling = None;
		mat.mainPass.enableLights = false;
		mat.shadows = false;

		super(quads, mat);

		quad = quads;
		shader = sh;
		animator = new KAnimator();

		if (texture != null)
			loadTexture(texture);
	}

	public function loadTexture(tex:Texture) {
		sparrow = null;
		setTexture(tex);

		animator.clear();
		animator.register("default", {
			frames: [new KFrame(tex, 0, 0, tex.width, tex.height)],
			framerate: 1,
			loop: true
		});
		animator.play("default");
	}

	public function loadSparrow(s:KSparrow) {
		sparrow = s;
		setTexture(s.tex);

		animator.clear();
		frame = null;
	}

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

	public function play(name:String, force:Bool = false):Bool
		return animator.play(name, force);

	public var finished(get, never):Bool;

	function get_finished()
		return animator.finished;

	function setTexture(tex:Texture) {
		material.texture = tex;
		shader.texture = tex;
	}

	override function sync(ctx) {
		updateInternal();

		super.sync(ctx);
	}

	function updateInternal()
	{
		final dt = Util.getDeltaTime();
		
		animator.update(dt * Main.TIME_SCALE);
		frame = animator.currentFrame;
		if (frame == null)
			return;

		final animFlipX = animator.currentAnim.flipX ?? false;
		final animFlipY = animator.currentAnim.flipY ?? false;
		final fflipX = (frame.xFlip != animFlipX) != flipX;
		final fflipY = (frame.yFlip != animFlipY) != flipY;

		shader.frame = new Vector4(frame.u, frame.v, frame.u2, frame.v2);

		final px = kPivot.x * frame.sourceWidth;
		final py = kPivot.y * frame.sourceHeight;

		final sx = kScale.x * (fflipX ? -1 : 1);
		final sy = kScale.y * (fflipY ? -1 : 1);

		tr.identity();
		tr.scale(frame.width, frame.height);
		tr.translate(frame.dx, frame.dy);
		tr.translate(-px, -py);
		tr.scale(sx, sy);
		tr.translate(px, py);
		tr.translate(-kOffset.x, kOffset.y);

		defaultTransform = tr;

		updateBounds();
	}

	function updateBounds() {
		kWidth = frame.sourceWidth * Math.abs(kScale.x);
		kHeight = frame.sourceHeight * Math.abs(kScale.y);

		if (frame.width <= 0 || frame.height <= 0)
			return;

		final b = quad._bounds;
		b.xMin = -frame.dx / frame.width;
		b.xMax = (frame.sourceWidth - frame.dx) / frame.width;
		b.yMin = -frame.dy / frame.height;
		b.yMax = (frame.sourceHeight - frame.dy) / frame.height;
	}
}

private class K3SpriteQuad extends Quads {
	public final _bounds = new Bounds();

	public function new() {
		super([
			new Point(0, 0),
			new Point(1, 0),
			new Point(0, 1),
			new Point(1, 1)
		], [
			new UV(0, 0),
			new UV(1, 0),
			new UV(0, 1),
			new UV(1, 1)
		]);
		addNormals();

		_bounds.xMin = 0;
		_bounds.yMin = 0;
		_bounds.zMin = 0;
		_bounds.xMax = 1;
		_bounds.yMax = 1;
		_bounds.zMax = 0;
	}

	override function getBounds():Bounds
		return _bounds;
}
