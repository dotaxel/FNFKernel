package kernel.ui;

import hxd.Window;
import h3d.Vector4;
import hxd.Timer;
import h2d.RenderContext;
import h2d.Font;
import h2d.Text;
import h2d.Graphics;
import h2d.Object;

class KStats extends Object {
	var font:Font;

	var fpsBack:Graphics;
	var fpsCounter:Text;
	var fpsLabel:Text;
	var memLabel:Text;

	var updateTmr = 0.;

	public function new() {
		super(null);

		font = Assets.loadFont("consolas");
		font.resizeTo(33);

		fpsBack = new Graphics();
		addChild(fpsBack);

		fpsCounter = new Text(font);
		fpsCounter.letterSpacing = -1.2;
		addChild(fpsCounter);

		fpsLabel = new Text(font);
		fpsLabel.text = "FPS";
		fpsLabel.letterSpacing = -2.4;
		fpsLabel.scale(0.65);
		addChild(fpsLabel);

		memLabel = new Text(font);
		memLabel.text = "FPS";
		memLabel.letterSpacing = -1.2;
		memLabel.scale(0.7);
		memLabel.color = new Vector4(185 / 255, 185 / 255, 185 / 255, 1);
		addChild(memLabel);
	}

	var timesUpdated = 0;

	override function sync(ctx:RenderContext) {
		super.sync(ctx);

		updateTmr -= Timer.dt;

		if (updateTmr <= 0) {
			var currentFps = timesUpdated == 0 ? 0 : Timer.fps();
			var currentMem = Util.getRamBytes();
			fpsCounter.text = Std.string(Math.round(currentFps));
			memLabel.text = Std.string(Util.formatBytes(currentMem, 1));

			fpsCounter.x = 4.8;
			fpsCounter.y = 2.4;
			memLabel.x = 4.8;
			memLabel.y = 2.4;

			fpsLabel.x = fpsCounter.x + fpsCounter.textWidth + 2.4;
			fpsLabel.y = fpsCounter.y + fpsCounter.textHeight - fpsLabel.textHeight * fpsLabel.scaleY - 1.2;
			memLabel.y = fpsCounter.y + fpsCounter.textHeight - 3.6;

			final bgW = Math.max(memLabel.textWidth * memLabel.scaleX, fpsCounter.textWidth * fpsCounter.scaleX + fpsLabel.textWidth * fpsLabel.scaleX) + 15.6;
			final bgH = fpsLabel.textHeight + memLabel.textHeight - 4.8;

			fpsBack.clear();
			fpsBack.beginFill(0xFF000000, 0.4);
			fpsBack.drawRoundedRect(0, 0, bgW, bgH, 4.8);
			fpsBack.endFill();

			if (timesUpdated > 0)
				updateTmr = 1.5;
				else
				updateTmr = 0.2;

			timesUpdated++;
		}
	}
}
