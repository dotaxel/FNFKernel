package kernel.system.graphics;

import h2d.Bitmap;
import h3d.mat.BlendMode;
import h2d.RenderContext;
import h3d.Vector4;
import hxsl.Shader;
import h3d.mat.Texture;
import h2d.Drawable;
import h2d.Tile;

// todo: use images
class KUIBar extends Bitmap {
	public var percent(default, set):Float;
	public var smoothing(default, set):Float;

	public var leftColor(default, set):Int;
	public var rightColor(default, set):Int;

	var _tile:Tile;

	inline function set_percent(v) {
		_s.interp = percent;
		return this.percent = v;
	}

	inline function set_smoothing(v) {
		_s.smooth = smoothing;
		return this.smoothing = v;
	}

	inline function set_leftColor(v) {
		_s.colorLeft = Vector4.fromColor(v);
		return this.leftColor = v;
	}

	inline function set_rightColor(v) {
		_s.colorRight = Vector4.fromColor(v);
		return this.rightColor = v;
	}

	var _s:KUIBarShader;

	public function new() {
		_s = new KUIBarShader();

		leftColor = 0xFFFF0000;
		rightColor = 0xFF00FF00;
		percent = 0.5;
		smoothing = 0.05;

		setTexture(Texture.fromColor(0xFFFFFF, 1.));
		addShader(_s);

		super(_tile);
	}

	public function setTexture(tex) {
		_s.tex = tex;
		_tile = Tile.fromTexture(tex);
	}
}

private class KUIBarShader extends Shader {
	static var SRC = {
		@param var tex:Sampler2D;
		@param var colorLeft:Vec4;
		@param var colorRight:Vec4;
		@param var interp:Float;
		@param var smooth:Float;
		var calculatedUV:Vec2;
		var pixelColor:Vec4;
		function fragment() {
			var fillCol = tex.get(calculatedUV);
			var threshold = (interp * 0.5) + 0.5;
			var t = step(threshold, calculatedUV.x);

			var fSmooth = smooth * 0.1;
			var t = smoothstep(threshold - fSmooth, threshold + fSmooth, calculatedUV.x);
			var rgb = mix(colorLeft.rgb, colorRight.rgb, t);

			pixelColor = vec4(rgb, fillCol.a);

			if (pixelColor.a < 0.01)
				discard;
		}
	}
}
