package kernel;

// import haxe.ui.Toolkit;
import kernel.scenes.Storymenu;
import hl.Gc;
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
import kernel.game.Level;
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
import kernel.system.KSceneMan;

class Kernel extends App {
	inline public static var MODS_ROOT:String = "./mods/";

	inline public static var WIDTH:Int = 1280;
	inline public static var HEIGHT:Int = 720;

	inline public static var HWIDTH:Float = .5 * WIDTH;
	inline public static var HHEIGHT:Float = .5 * HEIGHT;

	public static var TIME_SCALE:Float = 1;

	public static var instance:Kernel;
	public static var enginee:Engine;
	public static var window:Window;
	public static var insideReload:Bool = false;

	public var sceneman:KSceneMan;

	var gameplay:Gameplay;

	var foreground:KScene;
	var stats:KStats;

	override function init() {
		super.init();

		instance = this;

		window = Window.getInstance();
		enginee = engine;

		window.addEventTarget(onEvent);
		window.vsync = true;

		#if hldx
		@:privateAccess window.window.setDarkMode(true);
		#end

		// engine.backgroundColor = 0xff898989;
		engine.backgroundColor = 0xff000000;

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
			Level.initRegistry();

			sceneman = new KSceneMan();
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
	}

	override function render(e:Engine) {
		super.render(e);

		sceneman.render(e);
		foreground.render(e);
	}

	override function update(dt:Float) {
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

			Polymod.clearScripts();

			KUpdater.reset();
			sceneman.dispose();

			insideReload = true;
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
		Level.registry.loadEntries();

		// gameplay = new Gameplay("bopeebo");
		// sceneman.setScene3(gameplay);

		final story = new Storymenu();
		sceneman.setScene2(story);

		// final test = new AnimateTest();
		// setScene(test);

		Gc.major();

		insideReload = false;
	}
}
