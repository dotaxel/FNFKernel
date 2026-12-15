package kernel.scenes;

import kernel.system.anim.KFrameCollection;
import hxd.Key;
import h2d.RenderContext;
import haxe.Json;
import h2d.animate.AnimateJson.AnimationJson;
import h2d.animate.AnimateLibrary;
import h2d.animate.Animate;
import h2d.Scene;
import kernel.system.graphics.K2Sprite;

class AnimateTest extends Scene {
	var animate:Animate;
	var spr:K2Sprite;
	var g:h2d.Graphics;
	var g2:h2d.Graphics;

	public function new() {
		super();

		final atlas = AnimateLibrary.fromAnimate("images/characters/darnell");

		g = new h2d.Graphics(this);

		animate = new Animate(this, atlas);
		animate.setPosition(620, 100);
		animate.addAnimBySymbol("0", "Darnell Idle", true);
		animate.addAnimBySymbol("1", "darnell pose left", true);
		animate.addAnimBySymbol("2", "Darnell Pose Down", true);
		animate.addAnimBySymbol("3", "Darnell pose up", true);
		animate.addAnimBySymbol("4", "Darnell pose right", true);
		animate.play("0");

		g2 = new h2d.Graphics(this);
		spr = new K2Sprite();
		spr.frames = KFrameCollection.fromSparrow(Assets.rImages("characters/darnell.png"), Assets.rImages("characters/darnell.xml"));
		spr.animator.registerByPrefix("0", "Idle");
		spr.animator.registerByPrefix("1", "Pose Left");
		spr.animator.registerByPrefix("2", "Pose Down");
		spr.animator.registerByPrefix("3", "Pose Up");
		spr.animator.registerByPrefix("4", "Pose Right");
		spr.animator.play("0");
		spr.flipX = true;
		addChild(spr);
	}

	var i = 0;

	override function sync(ctx:RenderContext) {
		super.sync(ctx);

		if (Key.isPressed(Key.SPACE)) {
			i++;

			if (i > 4)
				i = 0;
			animate.play(Std.string(i));
			spr.animator.play(Std.string(i));
		}

		final dt = hxd.Timer.dt;

		g.clear();
		var b = animate.getBounds();
		g.beginFill(0x5FFF0000);
		g.drawRect(b.x, b.y, b.width, b.height);

		g2.clear();
		var b = spr.getBounds();
		g2.beginFill(0x5F0000FF);
		g2.drawRect(b.x, b.y, b.width, b.height);
	}
}
