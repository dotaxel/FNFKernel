package kernel.system.anim;

import haxe.xml.Access;
import hxd.res.Any;
import h3d.mat.Texture;
import haxe.ds.StringMap;
import h2d.Tile;

@:access(kernel.system.anim.KFrame)
class KFrameCollection {
	public var texture:Texture;
	public var frames:Array<KFrame>;
	public var byName:StringMap<KFrame>;

	public function new(texture:Texture) {
		this.texture = texture;
		frames = [];
		byName = new StringMap<KFrame>();
	}

	public function addEmptyFrame(width:Float, height:Float):KFrame {
		final frame = new KFrame(Texture.fromColor(0xFF00FF));
		frame.width = width;
		frame.height = height;
		frame.sourceWidth = width;
		frame.sourceWidth = height;
		frame.u = frame.v = 0;
		frame.u2 = frame.v2 = 1;
		addFrame(frame);
		return frame;
	}

	public function exists(name:String):Bool
		return byName.exists(name);

	public function getByName(name:String):Null<KFrame>
		return byName.get(name);

	public function getByIndex(index:Int):Null<KFrame>
		return index < frames.length ? frames[index] : null;

	function addFrame(frame:KFrame) {
		final tw = texture.width;
		final th = texture.height;

		frame.u = frame.x / tw;
		frame.v = frame.y / th;
		frame.u2 = (frame.x + frame.width) / tw;
		frame.v2 = (frame.y + frame.height) / th;

		frames.push(frame);
	}

	public static function fromSparrow(textureResource:Any, xmlResource:Any) {
		var tex = textureResource.toTexture();
		var xml = xmlResource.toText();

		if (tex == null || xml == null)
			return null;

		final frames = new KFrameCollection(tex);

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
