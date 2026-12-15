package kernel.system;

import h2d.RenderContext;
import h2d.Scene;

class KScene extends Scene {
	public var fixed(default, set):Bool;

	inline function set_fixed(v) {
		if (v)
			scaleMode = AutoZoomKernel(1280, 720);
		else
			scaleMode = Resize;

		return this.fixed = v;
	}

	public function new(fixed = false) {
		super();

		this.fixed = fixed;
		// scaleMode = AutoZoom(1280, 720);
		// scaleMode = LetterBox(1280, 720, true);
	}

	override function sync(ctx:RenderContext) {
		checkResize();

		super.sync(ctx);
	}
}
