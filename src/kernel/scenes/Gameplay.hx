package kernel.scenes;

import h3d.Vector;
import h3d.Matrix;
import hxd.Key;
import hxd.Event;
import kernel.system.graphics.K3Sprite;
import h3d.scene.Graphics;
import kernel.game.Character;
import kernel.game.Stage;
import kernel.system.util.KMath;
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

	public var currentSong:String;

	public var chart:ChartFmt;

	public var audio:Playback;
	public var inst:Channel;
	public var vocalTracks:Array<Channel>;

	public var stage:Stage;
	public var hud:Object;

	public var characters:StringMap<Character>;
	public var strumLines:Array<StrumLine>;

	public var gameCamera:Camera;
	public var gameContainer:Object;

	public var hudCamera:Camera;
	public var hudContainer:Object;

	public function new(song:String) {
		super();

		instance = this;

		currentSong = song;

		chart = cast Json.parse(Assets.pSongs('$currentSong/chart.json').toText());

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

			gameContainer.visible = hudContainer.visible = false;
		}

		// audio
		{
			audio = new Playback();
			audio.bpm = chart.bpm;

			vocalTracks = [];

			inst = Util.buildAudioStream(Assets.pSongs('$currentSong/Inst.ogg'));
			audio.uploadChannel(inst);

			// TODO: resolve playerVocal or sum
			switch (chart.vocals) {
				case SINGLE:
					final track = Util.buildAudioStream(Assets.pSongs('$currentSong/Voices.ogg'));
					audio.uploadChannel(track);
					vocalTracks.push(track);
				case SPLIT_BY_ROLE | SPLIT_BY_SINGER:
					final list = chart.vocals == SPLIT_BY_ROLE ? ["Opponent", "Player", "Extra"] : chart.characters;
					for (option in list) {
						final asset = Assets.pSongs('$currentSong/Voices-$option.ogg');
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
		}
		Updater.register(this);

		Window.getInstance().addEventTarget(onEvent);
	}

	var xVel = 0;
	var yVel = 0;

	public function onEvent(e:Event) {
		switch (e.kind) {
			case EKeyDown:
				xVel = e.keyCode == Key.LEFT ? -1 : (e.keyCode == Key.RIGHT ? 1 : 0);
				yVel = e.keyCode == Key.UP ? -1 : (e.keyCode == Key.DOWN ? 1 : 0);
			case EKeyUp:
				xVel = (e.keyCode == Key.LEFT || e.keyCode == Key.RIGHT) ? 0 : xVel;
				yVel = (e.keyCode == Key.UP || e.keyCode == Key.DOWN) ? 0 : xVel;
            case _:
		}
	}

	public function update(dt:Float) {
		var cam = gameCamera;

		var forward = cam.target.sub(cam.pos);
		forward.y = 0;
		if (forward.lengthSq() > 0) forward.normalize();

		var right = forward.cross(cam.up);
		if (right.lengthSq() > 0) right.normalize();

		var move = new Vector();
		if (Key.isDown(Key.W)) move = move.add(forward);
		if (Key.isDown(Key.S)) move = move.sub(forward);
		if (Key.isDown(Key.D)) move = move.add(right);
		if (Key.isDown(Key.A)) move = move.sub(right);
		if (Key.isDown(Key.SPACE)) move = move.add(cam.up); // Up (-Y)
		if (Key.isDown(Key.SHIFT)) move = move.sub(cam.up); // Down (+Y)

		if (move.lengthSq() > 0) {
			move.normalize();
			move.scale(1000 * dt);

			cam.pos = cam.pos.add(move);
			cam.target = cam.target.add(move);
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
