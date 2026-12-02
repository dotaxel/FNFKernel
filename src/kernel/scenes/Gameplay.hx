package kernel.scenes;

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
import kernel.system.IUpdatable;
import kernel.system.Updater;
import h3d.scene.Object;
import kernel.game.arrows.input.CPUController;
import kernel.game.arrows.input.InputController;
import hxd.Window;
import kernel.game.arrows.StrumLine;
import haxe.Json;
import kernel.system.fmt.ChartFmt;
import kernel.Util;
import kernel.system.audio.Channel;
import kernel.system.audio.Playback;
import h3d.scene.RenderContext;
import h3d.scene.CameraController;

class Gameplay extends h3d.scene.Scene implements IUpdatable {
	public static var instance:Gameplay;

	static final basePos = new Vector();
	static final baseTarget = new Vector();

	public var currentSong:String;
	public var chart:ChartFmt;

	public var audio:Playback;
	public var gameCamera:Camera;
	public var gameContainer:Object;
	public var hudCamera:Camera;
	public var hudContainer:Object;

	public var cameraPosition:Vector;

	public var focusCharacter:Character;
	public var focusPoint:Vector = new Vector();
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

	public var eventTimeline:SongEventTimeline;

	public function new(song:String) {
		super();

		instance = this;

		currentSong = song;

		chart = cast Json.parse(Assets.rSongs('$currentSong/chart.json').toText());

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

			inst = Util.buildAudioStream(Assets.rSongs('$currentSong/Inst.ogg'));
			audio.uploadChannel(inst);

			// TODO: resolve playerVocal or sum
			switch (chart.vocals) {
				case SINGLE:
					final track = Util.buildAudioStream(Assets.rSongs('$currentSong/Voices.ogg'));
					audio.uploadChannel(track);
					vocalTracks.push(track);
				case SPLIT_BY_ROLE | SPLIT_BY_SINGER:
					final list = chart.vocals == SPLIT_BY_ROLE ? ["opponent", "player", "extra"] : chart.characters;
					for (option in list) {
						final asset = Assets.rSongs('$currentSong/Voices-$option.ogg', true);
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
			stage = Stage.registry.fetchByID(chart.stage);
			gameContainer.addChild(stage);

			// load characters
			characters = new StringMap();

			for (charID in chart.characters) {
				var character = Character.registry.fetchByID(charID);

				if (character == null)
					continue;

				character.setup();
				characters.set(charID, character);

				stage.addCharacter(character);
			}

			strumLines = [];

			for (i => data in chart.strumlines) {
				var singers = [
					for (_ in data.singers) {
						var c = Character.registry.fetchByID(_);
						if (c == null) continue;
						c;
					}
				];

				var strumLine = new StrumLine(data, audio, singers);
				strumLine.x = -Constants.NOTE_WIDTH * 2 + data.pivot * Main.WIDTH;
				strumLine.controller = data.role == PLAYER ? new InputController(strumLine, audio) : new CPUController(strumLine, audio);
				hudContainer.addChild(strumLine);

				strumLines.push(strumLine);
			}

			stage.setup();

			eventTimeline = new SongEventTimeline();
			eventTimeline.build(chart.events);
		}
		Updater.register(this);
	}

	public function focusCamera(character, x, y, z, easing, dur)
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

	public function update(dt:Float) {
		eventTimeline.update(audio.currentDecStep);

		// focus point
		if (focus)
		{
			var desiredX = focusPoint.x;
			var desiredY = focusPoint.y;
			var desiredZ = focusPoint.z;
		
			if (focusCharacter != null) {
				// final idleBounds = focusCharacter.idleBounds;

				// desiredX += focusCharacter.x + (idleBounds.xMax - idleBounds.xMin) * .5;
				// desiredY += focusCharacter.y + (idleBounds.yMax - idleBounds.yMin) * .5;
				final or = focusCharacter.characterOrigin;

				desiredX += focusCharacter.x + or.x * .5;
				desiredY += focusCharacter.y + or.y * .5;
			}
		
			final k = focusEasing.calculate(focusElapsed);

			cameraPosition.set(
				HMath.lerpTime(cameraPosition.x, desiredX, k, dt),
				HMath.lerpTime(cameraPosition.y, desiredY, k, dt),
				HMath.lerpTime(cameraPosition.z, desiredZ, k, dt)
			);
			focusElapsed = Math.min(1, focusElapsed + dt);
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
	}

	override function render(engine:Engine) {
		// game render pass
		{
			camera = gameCamera;

			gameContainer.visible = true;
			hudContainer.visible = false;

			super.render(engine);
		}

		// clear depth buf
		engine.clear(null, 1);

		// hud render pass
		{
			camera = hudCamera;

			gameContainer.visible = false;
			hudContainer.visible = true;

			super.render(engine);
		}

		// jst in case
		camera = gameCamera;
	}

	override function dispose() {
		super.dispose();

		audio.stop();
	}

	override function sync(ctx:RenderContext) {
		super.sync(ctx);
	}
}
