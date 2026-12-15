package kernel.scenes;

import hxd.Key;
import h2d.RenderContext;
import haxe.Json;
import h2d.animate.AnimateJson.AnimationJson;
import h2d.animate.AnimateLibrary;
import h2d.animate.Animate;
import h2d.Scene;

class AnimateTest extends Scene {
	var animate:Animate;
	var g:h2d.Graphics;

	public function new() {
		super();

		final atlas = AnimateLibrary.fromAnimate("images/characters/darnell");

		g = new h2d.Graphics(this);

		animate = new Animate(this, atlas);
		animate.setPosition(100, 100);
		animate.addAnimBySymbol("0", "Darnell Idle", true);
		animate.addAnimBySymbol("1", "darnell pose left", true);
		animate.addAnimBySymbol("2", "Darnell Pose Down", true);
		animate.addAnimBySymbol("3", "Darnell pose up", true);
		animate.addAnimBySymbol("4", "Darnell pose right", true);
		animate.play("0");
	}

	var i = 0;

	override function sync(ctx:RenderContext) {
		super.sync(ctx);

		if (Key.isPressed(Key.SPACE)) {
			i++;

			if (i > 4)
				i = 0;
			animate.play(Std.string(i));
		}

		final dt = hxd.Timer.dt;

		g.clear();
		var b = animate.getBounds();
		g.beginFill(0x5FFF0000);
		g.drawRect(b.x, b.y, b.width, b.height);
	}
}
