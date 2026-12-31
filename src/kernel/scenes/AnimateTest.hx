package kernel.scenes;

import h2d.filter.Outline;
import kernel.system.anim.KFrameCollection;
import hxd.Key;
import h2d.RenderContext;
import haxe.Json;
import h2d.animate.AnimateJson.AnimationJson;
import h2d.animate.AnimateLibrary;
import h2d.animate.Animate;
import h2d.Text;
import h2d.Scene;
import kernel.system.graphics.K2Sprite;

class AnimateTest extends Scene {
	var animate:Animate;
	var spr:K2Sprite;
	var g:h2d.Graphics;
	var g2:h2d.Graphics;
	var text:Text;

	public function new() {
		super();

		// camera.scaleX = camera.scaleY = 0.5;
		// camera.x -= 1280 / 2;
		// camera.y -= 720 / 2;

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
		spr.x = 50;
		spr.frames = Assets.loadAnimateFrames("characters/darnell");
		spr.animator.registerBySymbol("0", "Darnell Idle", true);
		spr.animator.registerBySymbol("1", "darnell pose left", true);
		spr.animator.registerBySymbol("2", "Darnell Pose Down", true);
		spr.animator.registerBySymbol("3", "Darnell pose up", true);
		spr.animator.registerBySymbol("4", "Darnell pose right", true);
		// spr.frames = Assets.loadSparrowFrames("characters/Nene");
		// spr.animator.registerByPrefix("0", "Idle", 4);
		spr.animator.play("0");
		addChild(spr);

		final font = Assets.loadBitmapFont("vcr-mono");
		font.resizeTo(32);

		text = new Text(font);
		text.x = 1280 * .5;
		text.y = 560;
		text.text = "";
		text.textAlign = Center;
		text.letterSpacing = -1;
		text.filter = new Outline(1);
		addChild(text);
	}

	var i = 0;

	override function sync(ctx:RenderContext) {
		super.sync(ctx);

		final frame = spr.frame;
		// text.text = 'Rotated: ${frame.rotated}';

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
