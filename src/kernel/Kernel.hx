package kernel;

import kernel.ui.KStats;
import hxd.WaitEvent;
import kernel.game.Song;
import kernel.scenes.AnimateTest;
import kernel.Assets;
import hxd.res.BitmapFont;
import hxd.fmt.bfnt.FontParser;
import kernel.game.notes.skin.NoteSkin;
import hxd.Timer;
import kernel.Util;
import hl.Gc;
import h3d.Engine;
import h3d.Vector4;
import hxd.Res;
import h2d.Text;
import h2d.Graphics;
import kernel.system.Updater;
import kernel.game.Stage;
import kernel.game.Character;
import h2d.Scene;
import hxd.Event;
import hxd.Key;
import bass.BASS;
import polymod.Polymod;
import h3d.mat.Texture;
import kernel.impl.KSparrow;
import hxd.App;
import kernel.scenes.Gameplay;
import kernel.system.KScene;
import hxd.Window;
import hxd.System;

class Kernel extends App {
	inline public static var WIDTH:Float = 1280;
	inline public static var HEIGHT:Float = 720;

	inline public static var HWIDTH:Float = .5 * WIDTH;
	inline public static var HHEIGHT:Float = .5 * HEIGHT;
	inline static var MODS_ROOT:String = "./mods/";

	public static var TIME_SCALE:Float = 1;

	public var gameplay:Gameplay;

	var foreground:KScene;
	var stats:KStats;

	override function init() {
		super.init();

		// setup shi
		{
			Res.initLocal();
			BASS.init(-1, 44100, 0);

			Polymod.onError = (err) -> {
				Sys.println('[ POLYMOD ] ${err.message}');
			};

			Stage.initRegistry();
			Character.initRegistry();
			NoteSkin.initRegistry();
			Song.initRegistry();
		}

		{
			foreground = new KScene();
			foreground.setPosition(6, 6);
			foreground.defaultSmooth = true;

			stats = new KStats();
			foreground.addChild(stats);
		}

		loadApp();

		Window.getInstance().addEventTarget(onEvent);
		Window.getInstance().vsync = true;

		h3d.Engine.getCurrent().backgroundColor = 0xFFa8a8a8;
	}

	override function render(e:Engine) {
		super.render(e);
		foreground.render(e);
	}

	override function update(dt:Float) {
		final engine = h3d.Engine.getCurrent();
		if (engine.width <= 0 || engine.height <= 0)
			return;

		super.update(dt);

		Updater.run();
	}

	override function dispose() {
		super.dispose();

		BASS.bfree();
	}

	function onEvent(event:Event) {
		switch (event.kind) {
			case EKeyDown:
				if (event.keyCode == Key.F5)
					loadApp(true);
			case _:
		}
	}

	function loadApp(isReload = false) {
		if (isReload) {
			trace("Reloading kernel");

			setScene(new Scene(), true);

			Polymod.clearScripts();
		}

		Polymod.addDefaultImport(hxd.Math, "HeapsMath");

		Polymod.init({
			modRoot: MODS_ROOT,
			dirs: ["mod0"],
			useScriptedClasses: true
		});

		// Polymod.registerAllScriptClasses();

		Stage.registry.loadEntries();
		Character.registry.loadEntries();
		NoteSkin.registry.loadEntries();
		Song.registry.loadEntries();

		//gameplay = new Gameplay("2hot");
		//setScene(gameplay);

		 final test = new AnimateTest();
		 setScene(test);
	}
}
