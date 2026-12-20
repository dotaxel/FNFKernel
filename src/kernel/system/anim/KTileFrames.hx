package kernel.system.anim;

import h3d.mat.Texture;

class KTileFrames extends KFrameCollection {
	var tex:Texture;

	public var tileWidth:Float;
	public var tileHeight:Float;

	public var tileSpacingX:Float;
	public var tileSpacingY:Float;

	public var numRows:Int = 0;
	public var numCols:Int = 0;

	public function new(texture:Texture) {
		this.tex = texture;

		super();
	}

	public static function fromTexture(texture:Texture, tileWidth:Float, tileHeight:Float, tileSpacingX:Float = 0, tileSpacingY:Float = 0) {
		var tileFrames = new KTileFrames(texture);
		tileFrames.tileWidth = tileWidth;
		tileFrames.tileHeight = tileHeight;
		tileFrames.tileSpacingX = tileSpacingX;
		tileFrames.tileSpacingY = tileSpacingY;

		var spacedWidth:Float = tileWidth + tileSpacingX;
		var spacedHeight:Float = tileHeight + tileSpacingY;

		var numRows:Int = (tileHeight == 0) ? 1 : Std.int((texture.height + tileSpacingY) / spacedHeight);
		var numCols:Int = (tileWidth == 0) ? 1 : Std.int((texture.width + tileSpacingX) / spacedWidth);

		for (j in 0...numRows) {
			for (i in 0...numCols) {
				tileFrames.addFrameFromRect(texture, '_tile_r${j}c${i}', i * spacedWidth, j * spacedHeight, tileWidth, tileHeight);
			}
		}

		tileFrames.numCols = numCols;
		tileFrames.numRows = numRows;
		return tileFrames;
	}
}
