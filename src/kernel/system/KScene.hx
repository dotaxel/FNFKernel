package kernel.system;

import h2d.RenderContext;
import h2d.Scene;

class KScene extends Scene {
	public var fixed(default, set):Bool;

	inline function set_fixed(v) {
		return this.fixed = v;
	}

	public function new(fixed = false) {
		super();

		this.fixed = fixed;
		// scaleMode = AutoZoom(1280, 720);
		// scaleMode = LetterBox(1280, 720, true);

		checkResize();
	}

	override function sync(ctx:RenderContext) {
		checkResize();

		super.sync(ctx);
	}

	override public function checkResize() {
		if (Kernel.enginee == null)
			return;

		if (!fixed) {
			super.checkResize();
			return;
		}

		var engineWidth = Kernel.enginee.width;
		var engineHeight = Kernel.enginee.height;

		if (Kernel.insideReload) {
			engineWidth = Kernel.WIDTH;
			engineHeight = Kernel.HEIGHT;
		}

		inline function setSceneSize(w:Int, h:Int) {
			if (w != this.width || h != this.height) {
				width = w;
				height = h;
				posChanged = true;
			}
		}

		inline function calcViewport(horizontal:ScaleModeAlign, vertical:ScaleModeAlign, zoom:Float) {
			viewportA = (zoom * 2) / engineWidth;
			viewportD = (zoom * 2) / engineHeight;
			viewportScaleX = viewportScaleY = zoom;
			if (horizontal == null)
				horizontal = Center;
			switch (horizontal) {
				case Left:
					viewportX = -1;
					offsetX = 0;
				case Right:
					viewportX = 1 - (width * viewportA);
					offsetX = engineWidth - width * zoom;
				default:
					// Simple `width * viewportA - 0.5` causes gaps between tiles
					viewportX = Math.floor((engineWidth - width * zoom) / (zoom * 2)) * viewportA - 1.;
					offsetX = Math.floor((engineWidth - width * zoom) / 2);
			}

			if (vertical == null)
				vertical = Center;
			switch (vertical) {
				case Top:
					viewportY = -1;
					offsetY = 0;
				case Bottom:
					viewportY = 1 - (height * viewportD);
					offsetY = engineHeight - height * zoom;
				default:
					viewportY = Math.floor((engineHeight - height * zoom) / (zoom * 2)) * viewportD - 1.;
					offsetY = Math.floor((engineHeight - height * zoom) / 2);
			}
		}

		var zoom = Math.min(engineWidth / Kernel.WIDTH, engineHeight / Kernel.HEIGHT);
		setSceneSize(Kernel.WIDTH, Kernel.HEIGHT);
		calcViewport(Center, Center, zoom);
	}
}
