import kernel.scenes.AnimateTest;
import kernel.Assets;
import hxd.res.BitmapFont;
import hxd.fmt.bfnt.FontParser;
import kernel.game.arrows.skin.NoteSkin;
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
import hxd.Window;
import hxd.System;

class Main extends hxd.App {
    inline public static var WIDTH:Float = 1280;
    inline public static var HEIGHT:Float = 720;

    inline public static var HWIDTH:Float = .5 * WIDTH;
    inline public static var HHEIGHT:Float = .5 * HEIGHT;

    public static var TIME_SCALE:Float = 1;
    static var MODS_ROOT:String = "./mods/";

    // workaround to display things on top of the main scene
	var globalOverlay:Scene;

	var gameplay:Gameplay;

	static function main() {
		hxd.Res.initLocal();
        BASS.init(-1, 44100, 0);

        Polymod.onError = (err) -> {
            trace(err.message);
        };

        Stage.initRegistry();
        Character.initRegistry();
        NoteSkin.initRegistry();

		new Main();
	}

	override function init() {
		super.init();

        @:privateAccess
        KSparrow.emptyTex = Texture.fromColor(0, 0);

        setupOverlay();

        loadApp();

        Window.getInstance().addEventTarget(onEvent);
        Window.getInstance().vsync = true;
        
		h3d.Engine.getCurrent().backgroundColor = 0xFF202020;
	}

	override function render(e:Engine) {
		super.render(e);
		overlay.render(e);
	}

    override function update(dt:Float) {
        super.update(dt);

        updateOverlay();

        Updater.run();
    }

    override function dispose() {
        super.dispose();

        BASS.bfree();
    }

    function onEvent(event : Event) {
        switch(event.kind) {
            case EKeyDown:
                if (event.keyCode == Key.F5)
                    loadApp();
            case _:
        }
    }

    var mustReload = false;
    function loadApp()
    {
        if (mustReload)
        {
            trace("RELOADING, RELOADING");

            setScene(new Scene(), true);
            
            Polymod.clearScripts();
        }

        Polymod.addDefaultImport(hxd.Math, "HeapsMath");

        Polymod.init({
            modRoot: MODS_ROOT,
            dirs:[""],
            useScriptedClasses: true
        });

        // Polymod.registerAllScriptClasses();

        Stage.registry.loadEntries();
        Character.registry.loadEntries();
        NoteSkin.registry.loadEntries();

        gameplay = new Gameplay("2hot");
		setScene(gameplay);

        // final test = new AnimateTest();
        // setScene(test);

        mustReload = true;
    }

    // overlay stuff
	var overlay:Scene;
	var fpsBack:Graphics;
	var fpsCounter:Text;
	var fpsLabel:Text;
	var memLabel:Text;

    function setupOverlay()
    {
		overlay = new Scene();
		overlay.defaultSmooth = true;
        // overlay.scaleMode = Fixed(1280, 720, 1, Center, Center);
		overlay.scaleMode = AutoZoom(1280, 720);

		fpsBack = new Graphics();
		fpsBack.x = 4;
		fpsBack.y = 4;
		fpsBack.beginFill(0xFF000000, 0.4);
		fpsBack.drawRect(0, 0, 1, 1);
		fpsBack.endFill();
		overlay.addChild(fpsBack);

        var font = Assets.loadFont("consolas");
		font.resizeTo(28);

		fpsCounter = new Text(font);
		fpsCounter.letterSpacing = -1;
		fpsCounter.x = 8;
		fpsCounter.y = 6;
		overlay.addChild(fpsCounter);

		fpsLabel = new Text(font);
		fpsLabel.text = "FPS";
		fpsLabel.letterSpacing = -2;
		fpsLabel.x = 8;
		fpsLabel.y = 6;
		fpsLabel.scale(0.65);
		overlay.addChild(fpsLabel);

		memLabel = new Text(font);
		memLabel.text = "FPS";
		memLabel.letterSpacing = -1;
		memLabel.x = 8;
		memLabel.y = 6;
		memLabel.scale(0.7);
		memLabel.color = new Vector4(185 / 255, 185 / 255, 185 / 255, 1);
		overlay.addChild(memLabel);
    }

    var fpsTmr = 0.;

    function updateOverlay()
    {
        fpsTmr -= Timer.dt;

        if (fpsTmr > 0)
            return;
        
		var currentFps = hxd.Timer.fps();
		var currentMem = Gc.stats().currentMemory;
		fpsCounter.text = Std.string(Math.round(currentFps));
		memLabel.text = Std.string(Util.formatBytes(currentMem, 1));

		fpsLabel.x = fpsCounter.x + fpsCounter.textWidth + 2;
		fpsLabel.y = fpsCounter.y + fpsCounter.textHeight - fpsLabel.textHeight * fpsLabel.scaleY - 1;
		memLabel.y = fpsCounter.y + fpsCounter.textHeight - 3;

		fpsBack.scaleX = Math.max(memLabel.textWidth * memLabel.scaleX, fpsCounter.textWidth * fpsCounter.scaleX + fpsLabel.textWidth * fpsLabel.scaleX) + 13;
		fpsBack.scaleY = fpsLabel.textHeight + memLabel.textHeight - 4;

		fpsTmr = 1.5;
    }
}
