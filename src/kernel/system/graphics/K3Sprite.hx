package kernel.system.graphics;

import h3d.prim.UV;
import h3d.col.Point;
import h3d.col.Bounds;
import h3d.prim.Quads;
import h3d.mat.Texture;
import h3d.Vector4;
import h3d.Matrix;
import h3d.scene.RenderContext;
import kernel.system.graphics.shaders.K3SpriteShader;
import h3d.mat.Material;
import h3d.Vector;
import kernel.system.anim.KAnimator;
import kernel.system.anim.KFrame;
import kernel.system.anim.KFrameCollection;
import kernel.system.interfaces.IKSprite;
import h3d.scene.Mesh;
import h3d.mat.BlendMode;

class K3Sprite extends Mesh implements IKSprite {
	@:reference(_base.frames)
	public var frames:KFrameCollection;
	@:reference(_base.frame)
	public var frame:KFrame;
	@:reference(_base.animator)
	public var animator:KAnimator;

	@:reference(_base.kOffset)
	public var kOffset:Vector;
	@:reference(_base.kScale)
	public var kScale:Vector;
	@:reference(_base.kRotation)
	public var kRotation:Vector;
	@:reference(_base.kPivot)
	public var kPivot:Vector;
	@:reference(_base.kParallax)
	public var kParallax:Vector;

	@:reference(_base.kColor)
	public var kColor:Vector4;

	@:reference(_base.width)
	public var width:Float;
	@:reference(_base.height)
	public var height:Float;

	@:reference(_base.frameWidth)
	public var frameWidth:Float;
	@:reference(_base.frameHeight)
	public var frameHeight:Float;

	@:reference(_base.flipX)
	public var flipX:Bool;
	@:reference(_base.flipY)
	public var flipY:Bool;

	var _base:KSpriteBase;
	var _shader:K3SpriteShader;
	var _quads:K3SpriteQuad;
	var _material:Material;
	var _t:Texture;

	public function new() {
		_base = new KSpriteBase();

		_quads = new K3SpriteQuad();
		_shader = new K3SpriteShader();
		_material = Material.create(Texture.fromColor(0xFFFFFF, 1.));

		_material.mainPass.addShader(_shader);
		_material.blendMode = BlendMode.Alpha;
		_material.mainPass.depth(false, LessEqual);
		_material.mainPass.culling = None;
		_material.mainPass.enableLights = false;
		_material.shadows = false;

		_quads._bounds = _base._bounds3;

		super(_quads, _material);
	}

	var trans = new Matrix();

	function updateQuad() @:privateAccess {
		_base.update(hxd.Timer.dt);
		_base._render();

		if (_t != _base.frame.innerTex) {
			_shader.texture = _base.frame.innerTex;
			_material.texture = _base.frame.innerTex;
			_t = _base.frame.innerTex;
		}

		final tex = _base.frame.innerTex;

		_shader.frame = new Vector4(frame.u, frame.v, frame.u2, frame.v2);
		//_shader.color = kColor;

		trans.identity();
		trans.scale(_base._renderRect.width, _base._renderRect.height);
		trans.scale(_base._renderScale.x, _base._renderScale.y);
		trans.translate(_base._renderOffset.x, _base._renderOffset.y);

		defaultTransform = trans;
		_quads._bounds = _base._bounds3;
	}

	override function sync(ctx:RenderContext) @:privateAccess {
		super.sync(ctx);

		updateQuad();
	}

	public function loadTexture(tex:Texture)
		_base.loadTexture(tex);

	public function updateHitbox()
		_base.updateHitbox();

	public function centerOffset()
		_base.updateHitbox();

	public function centerOrigin()
		_base.centerOrigin();
}

private class K3SpriteQuad extends Quads {
	public var _bounds:Bounds = new Bounds();

	public function new() {
		super([new Point(0, 0), new Point(1, 0), new Point(0, 1), new Point(1, 1)], [new UV(0, 0), new UV(1, 0), new UV(0, 1), new UV(1, 1)]);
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
