package kernel.scenes;

import kernel.game.Song;
import kernel.game.notes.mod.Modman;
import kernel.system.K3Scene;
import motion.easing.IEasing;
import kernel.game.events.SongEventTimeline;
import h3d.Vector;
import h3d.Matrix;
import hxd.Key;
import hxd.Event;
import kernel.system.graphics.K3Sprite;
import h3d.scene.Graphics;
import kernel.game.Character;
import kernel.game.Stage;
import kernel.system.util.KMath;
import hxd.Math as HMath;
import h3d.Engine;
import h3d.Camera;
import haxe.ds.StringMap;
import h3d.scene.Object;
import kernel.game.notes.input.CPUController;
import kernel.game.notes.input.InputController;
import hxd.Window;
import kernel.game.notes.StrumLine;
import haxe.Json;
import kernel.system.fmt.ChartFmt;
import kernel.Util;
import kernel.system.audio.Channel;
import kernel.system.audio.Playback;
import h3d.scene.RenderContext;
import h3d.scene.CameraController;

class Gameplay extends K3Scene {
	public static var instance:Gameplay;

	static final basePos = new Vector();
	static final baseTarget = new Vector();

	public var song:Song;

	@:redirect(song.chart)
	public var chart:ChartFmt;

	public var audio:Playback;
	public var gameCamera:Camera;
	public var gameContainer:Object;
	public var hudCamera:Camera;
	public var hudContainer:Object;

	public var cameraPosition:Vector;

	public var focusCharacter:Character;
	public var focusPoint:Vector = new Vector();
	public var focusZoom:Float = 1;
	public var focusEasing:IEasing;
	public var focusDuration:Float;

	var focus:Bool = false;
	var focusElapsed:Float = 0;

	public var inst:Channel;
	public var vocalTracks:Array<Channel>;

	public var stage:Stage;
	public var hud:Object;

	public var characters:StringMap<Character>;
	public var strumLines:Array<StrumLine>;
	public var modman:Modman;

	public var eventTimeline:SongEventTimeline;

	var gDebugGfx:Graphics;
	var hDebugGfx:Graphics;
	var debugMode:Bool;

	public function new(id:String) {
		super();

		instance = this;

		song = Song.registry.fetchByID(id);

		// cameras
		{
			gameCamera = this.camera;
			hudCamera = new Camera();

			gameContainer = new Object(this);
			hudContainer = new Object(this);

			gameCamera.pos.set(Main.HWIDTH, Main.HHEIGHT, KMath.matchOrthoZ(gameCamera.fovY));
			gameCamera.target.set(Main.HWIDTH, Main.HHEIGHT, 0);
			gameCamera.up.set(0, -1, 0);
			gameCamera.zFar = 10000000;

			hudCamera.pos.set(Main.HWIDTH, Main.HHEIGHT, KMath.matchOrthoZ(hudCamera.fovY));
			hudCamera.target.set(Main.HWIDTH, Main.HHEIGHT, 0);
			hudCamera.up.set(0, -1, 0);

			cameraPosition = new Vector();

			gameContainer.visible = hudContainer.visible = false;
		}

		// audio
		{
			audio = new Playback();
			audio.bpm = chart.bpm;

			vocalTracks = [];

			inst = Util.buildAudioStream(Assets.rData('songs/${song.id}/Inst.ogg'));
			audio.uploadChannel(inst);

			// TODO: resolve playerVocal or sum
			switch (chart.vocals) {
				case SINGLE:
					final track = Util.buildAudioStream(Assets.rData('songs/${song.id}/Voices.ogg'));
					audio.uploadChannel(track);
					vocalTracks.push(track);
				case SPLIT_BY_ROLE | SPLIT_BY_SINGER:
					final list = chart.vocals == SPLIT_BY_ROLE ? ["opponent", "player", "extra"] : chart.characters;
					for (option in list) {
						final asset = Assets.rSongs('${song.id}/Voices-$option.ogg', true);
						if (asset != null) {
							final track = Util.buildAudioStream(asset);
							audio.uploadChannel(track);
							vocalTracks.push(track);
						}
					}
				case NONE:
			}

			audio.play();
		}

		// gameplay
		{
			stage = Stage.registry.fetchByID(chart.stage) ?? Stage.registry.fetchByID("default");
			addChildGame(stage);

			// load characters
			characters = new StringMap();

			for (charID in chart.characters) {
				var character = Character.registry.fetchByID(charID);

				if (character == null)
					continue;

				//character.setup();
				characters.set(charID, character);

				stage.addCharacter(character);
			}

			strumLines = [];
			modman = new Modman();

			for (i => data in chart.strumlines) {
				var singers = [
					for (_ in data.singers) {
						var c = Character.registry.fetchByID(_);
						if (c == null) continue;
						c;
					}
				];

				var strumLine = new StrumLine(data, i, audio, singers);
				strumLine.x = -Constants.NOTE_WIDTH * 2 + data.pivot * Main.WIDTH;
				strumLine.y = 75;
				strumLine.controller = data.role == PLAYER ? new InputController(strumLine, audio) : new CPUController(strumLine, audio);
				addChildHUD(strumLine);

				strumLines.push(strumLine);
			}

			modman.attachStrumlines(strumLines);

			//stage.setup();

			eventTimeline = new SongEventTimeline();
			eventTimeline.build(chart.events);
		}

		// setup all stuff
		{
		      for (char in characters)
			      char.setup();

			stage.setup();

			song.setup();
		}

		gDebugGfx = new Graphics();
		addChild(gDebugGfx);

		hDebugGfx = new Graphics();
		addChild(hDebugGfx);

		gDebugGfx.visible = hDebugGfx.visible = false;
		gDebugGfx.material.mainPass.depthTest = hDebugGfx.material.mainPass.depthTest = Always;
	}

	override function sync(ctx:RenderContext) {
		final dt = Util.getDeltaTime();

		if (Key.isPressed(Key.F2))
			debugMode = !debugMode;

		eventTimeline.update(audio.currentDecStep);

		emitDebugGfx(gDebugGfx, gameContainer, 0xFF0000);
		emitDebugGfx(hDebugGfx, hudContainer, 0x00FF00);

		// focus point
		if (focus)
		{
			var desiredX = focusPoint.x;
			var desiredY = focusPoint.y;
			var desiredZ = focusPoint.z;

			if (focusCharacter != null) {
				final charBounds = focusCharacter.idleBounds;

				desiredX += focusCharacter.x + (charBounds.xMax - charBounds.xMin) * .5;
				desiredY += focusCharacter.y + (charBounds.yMax - charBounds.yMin) * .5;
				// final or = focusCharacter.characterOrigin;

				// desiredX += focusCharacter.x + or.x * .5;
				// desiredY += focusCharacter.y + or.y * .5;
			}

			desiredZ = focusPoint.z;

			if (focusDuration == 0)
				cameraPosition.set(desiredX, desiredY, desiredZ);
			else {
				final k = focusEasing.calculate(focusElapsed);

				cameraPosition.set(
					HMath.lerpTime(cameraPosition.x, desiredX, k, dt),
					HMath.lerpTime(cameraPosition.y, desiredY, k, dt),
					HMath.lerpTime(cameraPosition.z, desiredZ, k, dt)
				);
				focusElapsed = Math.min(1, focusElapsed + dt);
			}
		}
		// sync cameraPosition
		{
			basePos.set();
			baseTarget.set();

			basePos.z = KMath.matchOrthoZ(gameCamera.fovY);

			var forward = baseTarget.sub(basePos);
			forward.y = 0;
			if (forward.lengthSq() > 0)
				forward.normalize();

			var right = forward.cross(gameCamera.up);
			if (right.lengthSq() > 0)
				right.normalize();

			final offset:Vector = (right * cameraPosition.x) + (gameCamera.up * cameraPosition.y) + (forward * cameraPosition.z);

			gameCamera.pos = basePos - offset;
			gameCamera.target = baseTarget - offset;
		}

		super.sync(ctx);
	}

	override function render(engine:Engine) {
		// sync pass
		{
			gDebugGfx.visible = hDebugGfx.visible = gameContainer.visible = hudContainer.visible = true;
			_syncPass(engine);
			gDebugGfx.visible = hDebugGfx.visible = gameContainer.visible = hudContainer.visible = false;
		}

		// game render pass
		{
			camera = gameCamera;

			gameContainer.visible = true;
			hudContainer.visible = false;

			_renderNoSyncPass(engine);
		}
		// clear depth buf
		engine.clear(null, 1);

		// hud render pass
		{
			camera = hudCamera;

			gameContainer.visible = false;
			hudContainer.visible = true;

			_renderNoSyncPass(engine);
		}

		// debug render pass
		if (debugMode) {
			gameContainer.visible = false;
			hudContainer.visible = false;

			gDebugGfx.visible = true;
			hDebugGfx.visible = false;
			camera = gameCamera;
			_renderNoSyncPass(engine);

			gDebugGfx.visible = false;
			hDebugGfx.visible = true;
			camera = hudCamera;
			_renderNoSyncPass(engine);
		}
	}

	override function dispose() {
		super.dispose();

		audio.stop();
	}

	public function focusCamera(character, x, y, z, dur, ?easing)
	{
		focusCharacter = character;
		focusPoint.set(x,y,z);
		focusEasing = easing;
		focusDuration = dur;

		focus = true;
		focusElapsed = 0;
	}

	public function defocus()
	{
		focus = false;
	}

	public function addChildGame(o)
		return gameContainer.addChild(o);
	public function removeChildGame(o)
		return gameContainer.removeChild(o);

	public function addChildHUD(o)
		return hudContainer.addChild(o);
	public function removeChildHUD(o)
		return hudContainer.removeChild(o);

	private function emitDebugGfx(gfx, src, col)
	{
		gfx.clear();
		gfx.lineStyle(2, col, 1);

		inline function drawBounds(bounds)
		{
			// top l
			gfx.moveTo(bounds.xMin, bounds.yMin, bounds.zMin);
			// top r
			gfx.lineTo(bounds.xMax, bounds.yMin, bounds.zMin);
			// bottom r
			gfx.lineTo(bounds.xMax, bounds.yMax, bounds.zMin);
			// bottom l
			gfx.lineTo(bounds.xMin, bounds.yMax, bounds.zMin);
			// top l
			gfx.lineTo(bounds.xMin, bounds.yMin, bounds.zMin);
		}

		function walk(obj:Object)
		{
			for (o in obj)
			{
				drawBounds(o.getBounds());
				walk(o);
			}
		}

		walk(src);
	}
}
