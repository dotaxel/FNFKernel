package kernel.system;

import h2d.RenderContext;
import h2d.Scene;

class KScene extends h2d.Scene {
	public function new() {
		super();
		scaleMode = LetterBox(1280, 720, true);
	}

	override function sync(ctx:RenderContext) {
	      checkResize();

		super.sync(ctx);
	}
}
