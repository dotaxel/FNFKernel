package kernel.scenes.subscenes;

import kernel.system.util.KMath;
import kernel.system.anim.KAtlasFrames;
import kernel.system.graphics.KAtlasText;
import h2d.RenderContext;
import hxd.Key;
import kernel.system.KScene;
import h2d.Bitmap;
import h2d.Tile;

class GamePause extends KScene {
	var bg:Bitmap;

	var ops = ["Resume", "Restart Song", "Exit"];

	var items:Array<KAtlasText>;
	var curSelected:Int = 0;

	public function new() {
		super();

		bg = new Bitmap(Tile.fromColor(0x000000, 1, 1, 0.6), this);
		bg.width = width;
		bg.height = height;

		items = [];

		for (i => option in ops) {
			final text = new KAtlasText({
				frames: Assets.loadSparrowFrames("fonts/funkin/bold"),
				casesAllowed: Upper
			});
			text.text = option;
			text.setPosition(0, (70 * i) + 30);
			addChild(text);

			items.push(text);
		}
	}

	var selected:Int = 0;

	// TODO: remove this ass workaround
	var frameCount:Int = -1;

	override function sync(ctx:RenderContext) {
		super.sync(ctx);

		frameCount++;

		if (frameCount == 0)
			return;

		var menuDiff = 0;
		if (Key.isPressed(Key.UP)) {
			menuDiff = -1;
		} else if (Key.isPressed(Key.DOWN)) {
			menuDiff = 1;
		}

		if (menuDiff != 0) {
			selected += menuDiff;

			if (selected < 0)
				selected = items.length - 1;
			if (selected >= items.length)
				selected = 0;
		}

		for (i => text in items) {
			var targetY = i - selected;
			var scaledY = KMath.scaleNum(targetY, 0, 1, 0, 1.3);

			text.x = hxd.Math.lerpTime(text.x, targetY * 20 + 90, 0.16, hxd.Timer.dt);
			text.y = hxd.Math.lerpTime(text.y, (scaledY * 120) + (Kernel.HEIGHT * 0.48), 0.16, hxd.Timer.dt);
			text.alpha = i == selected ? 1 : 0.4;
		}

		if (Key.isPressed(Key.ENTER)) {
			switch (selected) {
				case 0:
					close();
				default:
					trace("para ahi wachp");
			}
		}
	}
}
