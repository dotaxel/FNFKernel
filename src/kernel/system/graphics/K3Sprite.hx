package kernel.system.graphics;

import kernel.system.interfaces.IKSprite;
import kernel.system.graphics.shaders.K3SpriteShader;
import h3d.mat.Texture;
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
class K3Sprite extends Mesh implements IUpdatable implements IKSprite {
	var texture:Texture;
	var quads:Quads;

	public var kOffset:Vector;
	public var kScale:Vector;
	public var kParallax:Vector;

    public var kPivot:Vector;

    public var flipX:Bool = false;
    public var flipY:Bool = false;

	public var shader:K3SpriteShader;

	public function new(texture:Texture) {
		this.texture = texture;

		quads = new Quads([new Point(0, 0), new Point(1, 0), new Point(0, 1), new Point(1, 1)], [new UV(0, 0), new UV(1, 0), new UV(0, 1), new UV(1, 1)]);
		quads.addNormals();

		shader = new K3SpriteShader();
		shader.texture = texture;
		shader.frame = new Vector4(0, 0, 1, 1);

		material = Material.create(texture);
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

	var tr = new Matrix();

	override function draw(ctx:RenderContext) {
		super.draw(ctx);
	}

	override function emit(ctx:RenderContext) {
		super.emit(ctx);
	}

	public function update(dt:Float) {
		final px = kPivot.x * texture.width;
		final py = kPivot.y * texture.height;

		final sx = kScale.x * (flipX ? -1 : 1);
		final sy = kScale.y * (flipY ? -1 : 1);

		tr.identity();
		tr.scale(texture.width, texture.height);
		// tr.translate(frame.dx, frame.dy);
		tr.translate(-px, -py);
		tr.scale(sx, sy);
		tr.translate(px, py);
		tr.translate(-kOffset.x, kOffset.y);

		defaultTransform = tr;
	}
}