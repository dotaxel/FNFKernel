package kernel.system.anim;

import haxe.xml.Access;
import hxd.res.Any;

@:access(kernel.system.anim.KFrame)
class KAtlasFrames extends KFrameCollection {
	public function addAtlas(atlas:KAtlasFrames) {
		if (this == atlas)
			return;
		for (frame in atlas.frames)
			this.addFrame(frame);
	}

	public static function fromSparrow(textureResource:Any, xmlResource:Any) {
		var tex = textureResource.toTexture();
		var xml = xmlResource.toText();

		if (tex == null || xml == null)
			return null;

		final frames = new KAtlasFrames();

		final data = new Access(Xml.parse(xml).firstElement());

		for (texture in data.nodes.SubTexture) {
			if (!texture.has.width && texture.has.w)
				throw "Sparrow v1 is not supported, use Sparrow v2";
			final frame = new KFrame(tex);

			var name = texture.att.name;
			var trimmed = texture.has.frameX;
			var rotated = (texture.has.rotated && texture.att.rotated == "true");
			var flipX = (texture.has.flipX && texture.att.flipX == "true");
			var flipY = (texture.has.flipY && texture.att.flipY == "true");

			var rectX = Std.parseFloat(texture.att.x);
			var rectY = Std.parseFloat(texture.att.y);
			var rectW = Std.parseFloat(texture.att.width);
			var rectH = Std.parseFloat(texture.att.height);

			var sizeX = 0;
			var sizeY = 0;
			var sizeW = rectW;
			var sizeH = rectH;

			if (trimmed) {
				sizeX = Std.parseInt(texture.att.frameX);
				sizeY = Std.parseInt(texture.att.frameY);
				sizeW = Std.parseInt(texture.att.frameWidth);
				sizeH = Std.parseInt(texture.att.frameHeight);
			}

			// var angle = rotated ? FlxFrameAngle.ANGLE_NEG_90 : FlxFrameAngle.ANGLE_0;

			var offsetX = -sizeX;
			var offsetY = -sizeY;
			var sourceW = sizeW;
			var sourceH = sizeH;

			if (rotated && !trimmed) {
				sourceW = sizeH;
				sourceH = sizeW;
			}

			// Prevents issues caused by adding frames of size 0
			if (rectW == 0 || rectH == 0) {
				if (!trimmed) {
					sizeW = 1;
					sizeH = 1;
				}

				var frame = frames.addEmptyFrame(sizeW, sizeH);
				frame.name = name;
				frame.dx = offsetX;
				frame.dy = offsetY;

				continue;
			}

			frame.name = name;
			frame.x = rectX;
			frame.y = rectY;
			frame.width = rectW;
			frame.height = rectH;
			frame.sourceWidth = sourceW;
			frame.sourceHeight = sourceH;
			frame.dx = offsetX;
			frame.dy = offsetY;
			frame.xFlip = flipX;
			frame.yFlip = flipY;
			frame.rotated = rotated;
			frames.addFrame(frame);
		}

		return frames;
	}
}
