package kernel.scenes.subscenes;

import kernel.system.anim.KAtlasFrames;
import kernel.system.graphics.KAtlasText;
import h2d.RenderContext;
import hxd.Key;
import kernel.system.KScene;
import h2d.Bitmap;
import h2d.Tile;

class GamePause extends KScene {
	var bg:Bitmap;
	var text:KAtlasText;

	public function new() {
		super();

		bg = new Bitmap(Tile.fromColor(0x000000, 1, 1, 0.4), this);
		bg.width = width;
		bg.height = height;

		text = new KAtlasText({
			frames: Assets.loadSparrowFrames("fonts/funkin/default"),
			allowCases: false
		});
		text.text = "Test Sugoi";
		text.setPosition(200, 200);
		addChild(text);
	}

	override function sync(ctx:RenderContext) {
		super.sync(ctx);

		if (Key.isPressed(Key.ESCAPE)) {
			close();
		}
	}
}
