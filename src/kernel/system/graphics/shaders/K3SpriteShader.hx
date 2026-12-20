package kernel.system.graphics.shaders;

import hxsl.Shader;

class K3SpriteShader extends Shader {
	static var SRC = {
		@param var texture:Sampler2D;
		@param var frame:Vec4;
		// @param var color:Vec4;
		var calculatedUV:Vec2;
		var pixelColor:Vec4;
		function fragment() {
			var uv1:Vec2 = frame.xy;
			var uv2:Vec2 = frame.zw;

			pixelColor = texture.get(mix(uv1, uv2, calculatedUV));
			if (pixelColor.a < 0.01)
				discard;
		}
	}
}
