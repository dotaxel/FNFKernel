package kernel.system.graphics;

import kernel.system.interfaces.IKSprite;
import kernel.system.graphics.shaders.K3SpriteShader;
import kernel.impl.KSparrow;
import h3d.prim.UV;
import kernel.impl.KSparrow.SparrowFrame;
import h3d.Matrix;
import h3d.prim.Plane2D;
import h3d.Vector;
import h3d.Vector4;
import hxsl.Shader;
import kernel.system.Updater;
import kernel.system.IUpdatable;
import h3d.scene.RenderContext;
import kernel.system.anim.KAnimator;
import h3d.col.Point;
import h3d.mat.Material;
import h3d.prim.Quads;
import h3d.scene.Mesh;

@:access(h2d.Tile)
class K3SparrowSprite extends Mesh implements IUpdatable implements IKSprite {
	var sparrow:KSparrow;

	var quads:Quads;
	var animator:KAnimator;

	public var kOffset:Vector;
	public var kScale:Vector;
	public var kParallax:Vector;

    public var kPivot:Vector;

    public var flipX:Bool = false;
    public var flipY:Bool = false;

	public var shader:K3SpriteShader;

	public function new(sparrow:KSparrow) {
		this.sparrow = sparrow;

		animator = new KAnimator(sparrow.tex);

		quads = new Quads([new Point(0, 0), new Point(1, 0), new Point(0, 1), new Point(1, 1)], [new UV(0, 0), new UV(1, 0), new UV(0, 1), new UV(1, 1)]);
		quads.addNormals();

		shader = new K3SpriteShader();
		shader.texture = sparrow.tex;

		material = Material.create(sparrow.tex);
		material.mainPass.addShader(shader);
        material.blendMode = Alpha;
        material.mainPass.depthWrite = false;
        material.mainPass.depthTest = LessEqual;
        material.mainPass.culling = None;
        material.mainPass.enableLights = false;
        material.castShadows = false;
        material.receiveShadows = false;

		super(quads, material);

		kOffset = new Vector();
		kScale = new Vector(1, 1);
        kPivot = new Vector(0.5, 0.5);
        kParallax = new Vector(1, 1);

		Updater.register(this);
	}

	public function addAnimation(name:String, key:String, framerate:Int = 30, loop:Bool = true, flipX:Bool = false, flipY:Bool = false) {
		final frames = sparrow.getByPrefix(key);

		if (frames.length == 0) {
			trace("unknown anim: " + key);
			return;
		}

		animator.registerAnimation(name, {
			frames: cast frames,
			framerate: framerate,
			loop: loop,
			flipX: flipX,
			flipY: flipY
		});
	}

	var tr = new Matrix();

	override function draw(ctx:RenderContext) {
		super.draw(ctx);
	}

	override function emit(ctx:RenderContext) {
		super.emit(ctx);
	}

	// should we move ts to KAnimator itself
	public function update(dt:Float) {
		animator.update();

		if (animator.currentFrame == null)
			return;
		
		final frame:SparrowFrame = cast animator.currentFrame;

		final fflipX = frame.xFlip != flipX;
		final fflipY = frame.yFlip != flipY;

		shader.frame = new Vector4(frame.u, frame.v, frame.u2, frame.v2);

		final px = kPivot.x * frame.sourceSize.x;
		final py = kPivot.y * frame.sourceSize.y;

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
	}
}