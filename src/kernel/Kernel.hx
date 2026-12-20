package kernel;

// import haxe.ui.Toolkit;
import hxd.Event;
import hxd.Res;
import hxd.Key;
import hxd.App;
import hxd.Window;
import hxd.System;
import h2d.Scene;
import h3d.Engine;
import bass.BASS;
import polymod.Polymod;
import kernel.game.Song;
import kernel.game.Stage;
import kernel.game.Character;
import kernel.game.notes.skin.NoteSkin;
import kernel.scenes.AnimateTest;
import kernel.scenes.Gameplay;
import kernel.system.KScene;
import kernel.system.util.KUpdater;
import kernel.ui.KStats;
import motion.actuators.SimpleActuator;
import motion.Actuate;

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
			// Toolkit.init();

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

			SimpleActuator.getTime = () -> hxd.Timer.lastTimeStamp * TIME_SCALE;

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

		SimpleActuator.stage_onEnterFrame();

		super.update(dt);

		KUpdater.run();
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

			// Polymod.clearScripts();
		}

		Polymod.addDefaultImport(hxd.Math, "HeapsMath");

		Polymod.init({
			modRoot: MODS_ROOT,
			dirs: ["mod0"],
			useScriptedClasses: true
		});

		Stage.registry.loadEntries();
		Character.registry.loadEntries();
		NoteSkin.registry.loadEntries();
		Song.registry.loadEntries();

		gameplay = new Gameplay("milf");
		setScene(gameplay);

		// final test = new AnimateTest();
		// setScene(test);
	}
}
