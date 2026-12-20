package kernel.system.graphics;

import h2d.col.Matrix;
import h3d.mat.Texture;
import kernel.system.anim.KFrame;
import kernel.system.anim.KAnimator;
import kernel.system.anim.KFrameCollection;
import h2d.Tile;
import h2d.RenderContext;
import h2d.Bitmap;
import kernel.system.graphics.IKSprite;
import h2d.Object;
import h3d.Vector4;
import h3d.Vector;
import h2d.Drawable;
import h2d.animate.internal.Timeline;
import h2d.animate.internal.AnimateRenderContext;
import h2d.animate.internal.FlashTileLayerContent;
import h2d.animate.internal.shaders.ColorAdd;
import haxe.ds.StringMap;

class K2Sprite extends Object implements IKSprite {
	@:reference(_base.zIndex)
	public var zIndex:Int;

	@:reference(_base.frames)
	public var frames:KFrameCollection;
	@:reference(_base.frame)
	public var frame:KFrame;
	@:reference(_base.animator)
	public var animator:KAnimator;
	@:reference(_base.animationOffsets)
	public var animationOffsets:StringMap<Vector>;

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
	var _bmp:InnerBitmap;
	var _tile:Tile;

	var _anim:Null<InnerAnimateWrap>;

	public function new() {
		super(null);

		_base = new KSpriteBase();
		_tile = @:privateAccess new Tile(null, 0, 0, 0, 0);
		_bmp = new InnerBitmap(_tile, this);
	}

	override function sync(ctx:RenderContext) {
		super.sync(ctx);

		_base.update(hxd.Timer.dt);
	}

	var _mat:Matrix;

	override function draw(ctx:RenderContext) {
		_base._render();

		if (frame == null)
			return;

		if (frame.isAnimate()) {
			if (_anim == null)
				_anim = new InnerAnimateWrap(this);

			if (_bmp != null)
				_bmp.visible = false;

			_anim.visible = true;

			_anim.timeline = frame.animateTimeline;
			_anim.frameIndex = frame.animateFrameIndex;

			_anim.scaleX = _base._renderScale.x;
			_anim.scaleY = _base._renderScale.y;
			_anim.setPosition(_base._renderOffset.x, _base._renderOffset.y);
			_anim.rotation = 0;
		} else {
			_bmp.visible = true;
			if (_anim != null)
				_anim.visible = false;

			@:privateAccess _tile.setTexture(frame.innerTex);
			_tile.setPosition(_base._renderRect.x, _base._renderRect.y);
			_tile.setSize(_base._renderRect.width, _base._renderRect.height);

			// if (frame.rotated) {
			//	_mat0.rotate(0, 0, frame.rotated ? -Math.PI / 2 : 0);
			//	_mat0.translate(0, frame.width);
			// }
			// _mat0.scale(_base._renderScale.x, _base._renderScale.y);
			// _mat0.translate(_base._renderOffset.x, _base._renderOffset.y);

			_bmp.scaleX = _base._renderScale.x;
			_bmp.scaleY = _base._renderScale.y;
			_bmp.setPosition(_base._renderOffset.x, _base._renderOffset.y);
			_bmp.rotation = 0;

			if (frame.rotated) {
				_bmp.rotation += -Math.PI / 2;
				_bmp.y += frame.width;
			}

			_bmp.color.r = kColor.r;
			_bmp.color.g = kColor.g;
			_bmp.color.b = kColor.b;
			_bmp.color.a = kColor.a;
		}

		super.draw(ctx);
	}

	public function loadTexture(tex:Texture)
		_base.loadTexture(tex);

	public function loadSolid(color:Int, width:Float, height:Float)
		_base.loadSolid(color, width, height);

	public function updateHitbox()
		_base.updateHitbox();

	public function centerOffset()
		_base.updateHitbox();

	public function centerOrigin()
		_base.centerOrigin();

	override function getBoundsRec(relativeTo:Object, out:h2d.col.Bounds, forSize:Bool) {
		_base._updateBounds();

		final b = _base._bounds2;
		if (!b.isEmpty()) {
			addBounds(relativeTo, out, b.xMin, b.yMin, b.xMax - b.xMin, b.yMax - b.yMin);
		}
	}
}

private class InnerBitmap extends Bitmap {
	override function getBoundsRec(relativeTo:Object, out:h2d.col.Bounds, forSize:Bool) {}
}

// TODO: coloring
private class InnerAnimateWrap extends Drawable {
	public var timeline:Null<Timeline>;
	public var frameIndex:Int = 0;

	var tileBatcher = new FlashTileLayerContent();
	var animateRenderContext = new AnimateRenderContext();

	public function new(parent:Object) {
		super(parent);
	}

	override function draw(ctx:RenderContext) {
		if (timeline == null)
			return;
		if (!ctx.beginDrawBatchState(this))
			return;

		timeline.currentFrame = frameIndex;

		animateRenderContext.drawableTarget = this;
		animateRenderContext.tileBatcher = tileBatcher;
		animateRenderContext.matrix.identity();

		timeline.draw(ctx, animateRenderContext);
		tileBatcher.popRender(ctx);
	}

	// getda fuck out bounds
	override function getBoundsRec(relativeTo:Object, out:h2d.col.Bounds, forSize:Bool) {}

	override function onRemove() {
		tileBatcher.dispose();
		super.onRemove();
	}
}
