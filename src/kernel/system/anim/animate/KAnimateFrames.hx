package kernel.system.anim.animate;

import kernel.system.anim.KAtlasFrames;
import h2d.animate.AnimateLibrary;
import h2d.animate.internal.SymbolItem;
import h2d.animate.internal.Timeline;

@:access(h2d.animate.AnimateLibrary)
class KAnimateFrames extends KAtlasFrames {
	public var libraries:Array<AnimateLibrary> = [];

	public function addLibrary(library:Null<AnimateLibrary>) {
		if (library == null || libraries.contains(library))
			return;
		libraries.push(library);
	}

	public function getSymbol(name:String):Null<SymbolItem> {
		for (library in libraries) {
			final symbol = library.getSymbol(name);
			if (symbol != null)
				return symbol;
		}
		return null;
	}

	public function getTimeline(idx:Int = 0):Null<Timeline> {
		final library = libraries[idx];
		return library?.timeline ?? null;
	}

	override function addAtlas(atlas:KAtlasFrames) {
		if (this == atlas)
			return;

		super.addAtlas(atlas);

		if (atlas is KAnimateFrames) {
			var animateFrames:KAnimateFrames = cast atlas;
			for (library in animateFrames.libraries)
				addLibrary(library);
		}
	}

	public static function fromLib(library:AnimateLibrary):KAnimateFrames {
		final frames = new KAnimateFrames();
		frames.addLibrary(library);

		// flixel animate does the same thing so
		for (name => tileData in library._tiles)
			@:privateAccess {
			final tile = tileData.t;
			final kf = new KFrame(tile.getTexture());

			kf.name = name;
			kf.x = tile.x;
			kf.y = tile.y;
			kf.width = tile.width;
			kf.height = tile.height;
			kf.sourceWidth = tile.width;
			kf.sourceHeight = tile.height;
			kf.dx = tile.dx;
			kf.dy = tile.dy;
			kf.rotated = tileData.rotated;

			frames.addFrame(kf);
		}

		return frames;
	}
}
