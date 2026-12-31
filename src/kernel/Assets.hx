package kernel;

import kernel.system.anim.animate.KAnimateFrames;
import kernel.system.anim.KAtlasFrames;
import kernel.system.anim.KFrameCollection;
import haxe.io.Path;
import hxd.res.BitmapFont;
import h2d.Font;
import hxd.Res;
import hxd.res.Any;
import h2d.animate.AnimateLibrary;

using StringTools;

@:keep
@:publicFields
class Assets {
	static function resolveRes(path:String, ?fileCaseUnsensitive:Null<Bool>) {
		if (fileCaseUnsensitive == true) {
			final dir = Path.directory(path);
			final file = Path.withoutDirectory(path);

			for (entry in Res.loader.fs.dir(dir))
				if (entry.name.toLowerCase() == file.toLowerCase())
					return Res.load(entry.path);
		} else if (exists(path))
			return Res.load(path);

		return null;
	}

	static function exists(path:String) {
		return Res.loader.fs.exists(path);
	}

	// PATH CALLS //
	static function pModels(path:String) {
		return 'models/$path';
	}

	static function pFonts(path:String) {
		return 'fonts/$path';
	}

	static function pImages(path:String) {
		return 'images/$path';
	}

	static function pData(path:String) {
		return 'data/$path';
	}

	static function pSounds(path:String) {
		return 'sounds/$path';
	}

	// RESOURCE CALLS //
	static function rModels(path:String, ?fcu:Bool) {
		return resolveRes(pModels(path), fcu);
	}

	static function rFonts(path:String, ?fcu:Bool) {
		return resolveRes(pFonts(path), fcu);
	}

	static function rImages(path:String, ?fcu:Bool) {
		return resolveRes(pImages(path), fcu);
	}

	static function rSongs(path:String, ?fcu:Bool) {
		return resolveRes('songs/$path', fcu);
	}

	static function rData(path:String, ?fcu:Bool) {
		return resolveRes(pData(path), fcu);
	}

	static function rSounds(path:String, ?fcu:Bool) {
		return resolveRes(pSounds(path), fcu);
	}

	static function loadBitmapFont(name:String, size:Int = 32):Font {
		final font = new BitmapFont(rFonts('$name.fnt').entry).toFont();
		font.resizeTo(size);
		return font;
	}

	static function loadFont(name:String, size:Int = 32):Font {
		var res = rFonts('$name.ttf');
		if (res == null)
			res = rFonts('$name.otf');
		final font = freetype.heaps.FreeTypeFont.fromBytes(res.entry.getBytes(), size, {
			chars: hxd.Charset.DEFAULT_CHARS,
			kerning: true,
		});

		return font;
	}

	static function load3DModelTexture(lib:hxd.fmt.hmd.Library, name:String) {
		// trace(Path.join([res.entry.directory, Path.withoutDirectory(name)]));
		final tex = resolveRes(Path.join([lib.resource.entry.directory, Path.withoutDirectory(name)])).toTexture();
		// i almost went crazy debugging this
		tex.wrap = Repeat;
		return tex;
	}

	static function load3DModel(name:String) {
		final res = rModels(name);
		final fs = res.entry.open();

		var hmd = new hxd.fmt.hmd.Reader(fs).readHeader();
		fs.close();
		final lib = new hxd.fmt.hmd.Library(res, hmd);

		return lib;
	}

	static function loadSparrowFrames(path:String):KAtlasFrames {
		return KAtlasFrames.fromSparrow(Assets.rImages('$path.png'), Assets.rImages('$path.xml'));
	}

	static function loadMultisparrowFrames(paths:Array<String>):KAtlasFrames {
		var atlasFrames = new KAtlasFrames();
		for (asset in paths)
			atlasFrames.addAtlas(Assets.loadSparrowFrames(asset));
		return atlasFrames;
	}

	static function loadAnimateFrames(path:String):KAnimateFrames {
		return KAnimateFrames.fromLib(loadAnimateLib(path));
	}

	static function loadAnimateLib(path:String):AnimateLibrary {
		return AnimateLibrary.fromAnimate(Assets.pImages(path));
	}
}
