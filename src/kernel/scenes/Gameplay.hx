package kernel.scenes;

import kernel.game.components.HealthIcon;
import motion.Actuate;
import motion.actuators.IGenericActuator;
import kernel.game.events.SongEvent.FocusCameraKind;
import hxd.res.Any;
import hxd.res.Resource;
import kernel.game.components.ComboPopup;
import kernel.game.notes.input.Scoring;
import h2d.filter.Outline;
import kernel.system.KScene;
import h2d.Text;
import h3d.mat.Texture;
import h3d.mat.Data.Filter;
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
import kernel.game.data.KChartData;
import kernel.Util;
import kernel.system.audio.KAudioChannel;
import kernel.system.audio.KConductor;
import h3d.scene.RenderContext;
import h3d.scene.CameraController;
import h2d.Scene as Scene2D;
import h2d.Camera as Camera2D;
import kernel.system.graphics.KUIBar;
import kernel.system.graphics.K2Sprite;

class Gameplay extends K3Scene {
	public static var instance:Gameplay;

	static final basePos = new Vector();
	static final baseTarget = new Vector();

	public var song:Song;
	@:redirect(song.chart)
	public var chart:KChartData;

	public var audio:KConductor;
	public var inst:KAudioChannel;
	public var vocalTracks:Array<KAudioChannel>;

	public var gameCamera:Camera;
	public var gameContainer:Object;

	public var hud3Camera:Camera;
	public var hud3Container:Object;

	public var hud2Container:KScene;
	public var hud2Camera:Camera2D;

	public var stage:Stage;

	public var characters:StringMap<Character>;
	public var strumLines:Array<StrumLine>;

	public var opponentStrumline:StrumLine;
	public var playerStrumline:StrumLine;

	public var healthIconLeft:HealthIcon;
	public var healthIconRight:HealthIcon;

	public var healthBarBG:K2Sprite;
	public var healthBar:KUIBar;
	public var playerHealth:Float = 1;
	public var playerHealthLerp:Float = 1;

	public var scoreText:Text;
	public var comboPopup:ComboPopup;
	public var missSoundCache:Array<Any> = [];

	public var songScore:Float = 0;
	public var songCombo:Int = 0;

	public var modman:Modman;
	public var eventTimeline:SongEventTimeline;

	var cameraPosition:Vector;
	var cameraZoom:Float = 1;

	var cameraZoomTween:IGenericActuator;
	var camTmr:Float = 0;
	var camCharacter:Character;
	var camPoint:Vector = new Vector();
	var camZoom:Float = 1;
	var camEasing:IEasing;
	var camDur:Float;
	var camTween:Bool = false;
	var camTp:Bool = false;

	var lastSongScore:Float = 0;

	var gDebugGfx:Graphics;
	var hDebugGfx:Graphics;
	var debugMode:Bool;

	public function new(id:String) {
		super();

		instance = this;

		song = Song.registry.fetchByID(id);

		// cameras and stuff
		{
			gameCamera = this.camera;
			hud3Camera = new Camera();

			gameContainer = new Object(this);
			hud3Container = new Object(this);

			gameCamera.pos.set(Kernel.HWIDTH, Kernel.HHEIGHT, KMath.matchOrthoZ(gameCamera.fovY));
			gameCamera.target.set(Kernel.HWIDTH, Kernel.HHEIGHT, 0);
			gameCamera.up.set(0, -1, 0);
			gameCamera.zFar = 10000000;

			hud3Camera.pos.set(Kernel.HWIDTH, Kernel.HHEIGHT, KMath.matchOrthoZ(hud3Camera.fovY));
			hud3Camera.target.set(Kernel.HWIDTH, Kernel.HHEIGHT, 0);
			hud3Camera.up.set(0, -1, 0);

			hud2Container = new KScene(true);
			hud2Container.defaultSmooth = true;

			cameraPosition = new Vector();
			cameraZoom = 1;

			gameContainer.visible = hud3Container.visible = false;
		}

		// audio
		{
			audio = new KConductor();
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
						final asset = Assets.rData('songs/${song.id}/Voices-$option.ogg', true);
						if (asset != null) {
							final track = Util.buildAudioStream(asset);
							audio.uploadChannel(track);
							vocalTracks.push(track);
						}
					}
				case NONE:
			}

			audio.play();

			// TODO: make this use BASS
			// i havent made bindings for SampleLoad so we cannot use that
			// and i have no space for installing again the msvc lol
			for (i in 0...3) {
				final snd = Assets.rSounds('miss$i.ogg');
				missSoundCache.push(snd);
			}
		}

		// gameplay components
		{
			stage = Stage.registry.fetchByID(chart.stage) ?? Stage.registry.fetchByID("default");
			addChildGame(stage);

			// load characters
			characters = new StringMap();

			for (charID in chart.characters) {
				var character = Character.registry.fetchByID(charID);

				if (character == null)
					continue;

				// character.setup();
				characters.set(charID, character);
			}

			strumLines = [];

			for (i => data in chart.strumlines) {
				var singers = [
					for (_ in data.singers) {
						var c = Character.registry.fetchByID(_);
						if (c == null) continue;
						c.role = data.role;
						c;
					}
				];

				var strumLine = new StrumLine(data, i, audio, singers);
				strumLine.x = -Constants.NOTE_WIDTH * 2 + data.pivot * Kernel.WIDTH;
				// classic vslice offset
				strumLine.x -= 48;
				strumLine.y = Constants.NOTE_WIDTH * .25 + 24;
				strumLine.controller = data.role == PLAYER ? new InputController(strumLine, audio) : new CPUController(strumLine, audio);
				addChildHUD3(strumLine);

				if (data.role == PLAYER && playerStrumline == null)
					playerStrumline = strumLine;
				else if (data.role == OPPONENT && opponentStrumline == null)
					opponentStrumline = strumLine;

				strumLines.push(strumLine);
			}

			for (i => char in characters)
				stage.addCharacter(char);
		}

		// foreground hud
		{
			final healthBarTex = Assets.rImages("healthBar.png").toTexture();
			healthBarTex.filter = Filter.Nearest;

			healthBarBG = new K2Sprite();
			healthBarBG.loadTexture(healthBarTex);
			healthBarBG.x = (Kernel.WIDTH - healthBarBG.width) * .5;
			healthBarBG.y = Kernel.HEIGHT * .9;
			addChildHUD2(healthBarBG);

			healthBar = new KUIBar();
			healthBar.x = healthBarBG.x + 4;
			healthBar.y = healthBarBG.y + 4;
			healthBar.scaleX = healthBarBG.width - 8;
			healthBar.scaleY = healthBarBG.height - 8;
			addChildHUD2(healthBar);

			healthIconLeft = opponentStrumline.getMainSinger().makeHealthIcon();
			healthIconLeft.y = healthBar.y - (healthIconLeft.height / 2);
			addChildHUD2(healthIconLeft);

			healthIconRight = playerStrumline.getMainSinger().makeHealthIcon();
			healthIconRight.y = healthIconRight.y = healthBar.y - (healthIconRight.height / 2);
			healthIconRight.flipX = !healthIconRight.flipX;
			addChildHUD2(healthIconRight);

			final font = Assets.loadFont("vcr-mono");
			font.resizeTo(16);

			scoreText = new Text(font);
			scoreText.x = Math.floor(healthBarBG.x + healthBarBG.width - 110);
			scoreText.y = Math.floor(healthBarBG.y + 30);
			scoreText.text = "Score: 0";
			scoreText.textAlign = Right;
			scoreText.letterSpacing = -1;
			scoreText.filter = new Outline(1);
			addChildHUD2(scoreText);

			comboPopup = new ComboPopup();
			addChildHUD2(comboPopup);
		}

		//  backend stuff
		{
			eventTimeline = new SongEventTimeline();
			eventTimeline.build(chart.events);

			modman = new Modman();
			modman.attachStrumlines(strumLines);

			if (playerStrumline != null) {
				playerStrumline.onNoteHit.on(StrumLine.SIGNAL, onNoteHit);
				playerStrumline.onNoteMiss.on(StrumLine.SIGNAL, onNoteMiss);
				playerStrumline.onHoldFrame.on(StrumLine.SIGNAL, onHoldFrame);
				playerStrumline.onHoldIncomplete.on(StrumLine.SIGNAL, onHoldIncomplete);
			}
		}

		// setup all stuff
		{
			for (char in characters)
				char.setup();

			stage.setup();
			song.setup();

			cameraZoom = stage.data.zoom;
		}

		// debug stuff
		{
			gDebugGfx = new Graphics();
			addChild(gDebugGfx);

			hDebugGfx = new Graphics();
			addChild(hDebugGfx);

			gDebugGfx.visible = hDebugGfx.visible = false;
			gDebugGfx.material.mainPass.depthTest = hDebugGfx.material.mainPass.depthTest = Always;
		}
	}

	override function sync(ctx:RenderContext) {
		final dt = Util.getDeltaTime();

		if (Key.isPressed(Key.F2))
			debugMode = !debugMode;

		eventTimeline.update(audio.time);

		emitDebugGfx(gDebugGfx, gameContainer, 0xFF0000);
		emitDebugGfx(hDebugGfx, hud3Container, 0x00FF00);

		// camera position
		{
			var desiredX = camPoint.x;
			var desiredY = camPoint.y;
			var desiredZ = camPoint.z;

			if (camCharacter != null) {
				final charBounds = camCharacter.idleBounds;

				desiredX += camCharacter.x + (charBounds.xMax - charBounds.xMin) * .5;
				desiredY += camCharacter.y + (charBounds.yMax - charBounds.yMin) * .5;

				desiredX += camCharacter.data.cameraOffsets.x;
				desiredY += camCharacter.data.cameraOffsets.y;

				final stageChar = stage.getCharacterData(camCharacter);

				if (stageChar != null) {
					desiredX += stageChar.cameraOffsets.x;
					desiredY += stageChar.cameraOffsets.y;
				}
			}

			desiredZ = camPoint.z;

			if (camTp) {
				cameraPosition.set(desiredX, desiredY, desiredZ);
				camTp = false;
			} else if (camTween) {
				final durSeconds = audio.stepDuration * camDur;
				final k = camEasing.calculate(camTmr / durSeconds);

				cameraPosition.set(HMath.lerpTime(cameraPosition.x, desiredX, k, dt), HMath.lerpTime(cameraPosition.y, desiredY, k, dt),
					HMath.lerpTime(cameraPosition.z, desiredZ, k, dt));

				camTmr = Math.min(durSeconds, camTmr + dt);
			} else {
				cameraPosition.set(HMath.lerpTime(cameraPosition.x, desiredX, 0.04, hxd.Timer.dt),
					HMath.lerpTime(cameraPosition.y, desiredY, 0.04, hxd.Timer.dt), HMath.lerpTime(cameraPosition.z, desiredZ, 0.04, hxd.Timer.dt));
			}

			stage.updateParallax(cameraPosition);
		}
		// sync cameraPosition
		{
			basePos.set();
			baseTarget.set();

			basePos.z = KMath.matchOrthoZ(gameCamera.fovY) / Math.max(0.0001, cameraZoom);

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

		// update hud
		{
			if (lastSongScore != songScore)
				scoreText.text = 'Score: ${Util.formatMoney(songScore, false, true)}';

			lastSongScore = songScore;

			playerHealth = hxd.Math.clamp(playerHealth, 0, 2);
			playerHealthLerp = hxd.Math.lerpTime(playerHealthLerp, playerHealth, 0.15, hxd.Timer.dt);
			healthBar.percent = 1 - playerHealthLerp;

			final POSITION_OFFSET = 26;
			healthIconRight.x = healthBarBG.x + (healthBarBG.width * (KMath.scaleNum(1 - healthBar.percent, 0, 2, 100, 0) * 0.01) - POSITION_OFFSET);
			healthIconLeft.x = healthBarBG.x
				+ (healthBarBG.width * (KMath.scaleNum(1 - healthBar.percent, 0, 2, 100, 0) * 0.01))
				- (healthIconLeft.width - POSITION_OFFSET);
		}

		super.sync(ctx);
	}

	override function render(engine:Engine) {
		// sync pass
		{
			gDebugGfx.visible = hDebugGfx.visible = gameContainer.visible = hud3Container.visible = true;
			_syncPass(engine);
			gDebugGfx.visible = hDebugGfx.visible = gameContainer.visible = hud3Container.visible = false;
		}

		// game render pass
		{
			camera = gameCamera;

			gameContainer.visible = true;
			hud3Container.visible = false;

			_renderNoSyncPass(engine);
		}
		// clear depth buf
		engine.clear(null, 1);

		// hud3 render pass
		{
			camera = hud3Camera;

			gameContainer.visible = false;
			hud3Container.visible = true;

			_renderNoSyncPass(engine);
		}

		// hud2 render pass
		{
			hud2Container.render(engine);
		}

		// debug render pass
		if (debugMode) {
			gameContainer.visible = false;
			hud3Container.visible = false;

			gDebugGfx.visible = true;
			hDebugGfx.visible = false;
			camera = gameCamera;
			_renderNoSyncPass(engine);

			gDebugGfx.visible = false;
			hDebugGfx.visible = true;
			camera = hud3Camera;
			_renderNoSyncPass(engine);
		}
	}

	override function dispose() {
		super.dispose();

		audio.stop();
	}

	// input
	function onNoteHit(diff:Float) {
		final noteDiff = diff * 1000;

		var score = Scoring.scoreNote(noteDiff);
		var daRating = Scoring.judgeNote(noteDiff);

		var healthChange = 0.0;
		var isComboBreak = false;
		switch (daRating) {
			case 'sick':
				healthChange = Constants.HEALTH_SICK_BONUS;
				isComboBreak = Scoring.JUDGEMENT_SICK_COMBO_BREAK;
			case 'good':
				healthChange = Constants.HEALTH_GOOD_BONUS;
				isComboBreak = Scoring.JUDGEMENT_GOOD_COMBO_BREAK;
			case 'bad':
				healthChange = Constants.HEALTH_BAD_BONUS;
				isComboBreak = Scoring.JUDGEMENT_BAD_COMBO_BREAK;
			case 'shit':
				healthChange = Constants.HEALTH_SHIT_BONUS;
				isComboBreak = Scoring.JUDGEMENT_SHIT_COMBO_BREAK;
		}

		applyScore(score, healthChange, false);
		popUpScore(daRating);
	}

	function onNoteMiss(diff:Float) {
		var score = Scoring.getMissScore();
		applyScore(score, Constants.HEALTH_MISS_PENALTY, true);
		playMissSound();
	}

	function onHoldFrame(progress:Float) {
		final dt = hxd.Timer.dt;

		playerHealth += Constants.HEALTH_HOLD_BONUS_PER_SECOND * dt;
		songScore += Scoring.SCORE_HOLD_BONUS_PER_SECOND * dt;
	}

	function onHoldIncomplete(remain:Float) {
		var healthChangeUncapped = remain * Constants.HEALTH_HOLD_DROP_PENALTY_PER_SECOND;
		var healthChange = hxd.Math.clamp(healthChangeUncapped, Constants.HEALTH_HOLD_DROP_PENALTY_MAX, 0);
		var scoreChange:Float = Scoring.SCORE_HOLD_DROP_PENALTY_PER_SECOND * remain;

		applyScore(scoreChange, healthChange, true);

		playMissSound();
	}

	function applyScore(scoreAdd:Float, healthAdd:Float, cBreak:Bool) {
		songScore += scoreAdd;
		playerHealth += healthAdd;

		if (cBreak)
			songCombo = 0;
		else
			songCombo++;
	}

	function popUpScore(daRating:String, ?combo:Int):Void {
		if (daRating == 'miss') {
			return;
		}
		if (combo == null)
			combo = songCombo;

		comboPopup.displayRating(daRating);
		if (combo >= 10)
			comboPopup.displayCombo(combo);
	}

	function playMissSound() {
		final res = missSoundCache[Math.round(Math.random() * 2)].toSound();
		res.play();
	}

	public function tweenCameraZoom(zoom:Float, stageRelative:Bool, duration:Float = 0, ?easing:IEasing) {
		if (cameraZoomTween != null)
			@:privateAccess cameraZoomTween.stop(null, false, false);

		var targetZoom = zoom * (!stageRelative ? 1 : stage.data.zoom);
		var targetZoom = zoom;

		if (duration > 0)
			cameraZoomTween = Actuate.tween(this, audio.stepDuration * duration, {cameraZoom: targetZoom}).ease(easing);
		else
			cameraZoom = targetZoom;
	}

	public function tweenCameraPos(character:Null<Character>, x:Float, y:Float, z:Float, easing:IEasing, duration:Float) {
		camCharacter = character;
		camPoint.set(x, y, z);
		camTmr = 0;
		camEasing = easing;
		camDur = duration;
		camTween = true;
	}

	public function focusCameraPos(character:Null<Character>, x:Float, y:Float, z:Float) {
		camCharacter = character;
		camPoint.set(x, y, z);
		camTween = false;
	}

	public function setCameraPos(character:Null<Character>, x:Float, y:Float, z:Float) {
		camPoint.set(x, y, z);
		camTp = true;
		camTween = false;
	}

	public function addChildGame(o)
		return gameContainer.addChild(o);

	public function removeChildGame(o)
		return gameContainer.removeChild(o);

	public function addChildHUD3(o)
		return hud3Container.addChild(o);

	public function removeChildHUD3(o)
		return hud3Container.removeChild(o);

	public function addChildHUD2(o)
		return hud2Container.addChild(o);

	public function removeChildHUD2(o)
		return hud2Container.removeChild(o);

	inline static final nZIndex:Float = 0.0001;
	inline static final nZIndexSub:Float = 0.00001;

	private inline function emitDebugGfx(gfx, src, col) {
		gfx.clear();
		gfx.lineStyle(1, col, 1);

		inline function drawBounds(bounds) {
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

		function walk(obj:Object) {
			for (o in obj) {
				if (o is Character)
					drawBounds(o.getBounds());
				walk(o);
			}
		}

		walk(src);
	}
}
