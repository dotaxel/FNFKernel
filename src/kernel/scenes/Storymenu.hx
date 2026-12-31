package kernel.scenes;

import motion.Actuate;
import haxe.ds.StringMap;
import kernel.game.data.KLevelData.KLevelProp;
import h3d.Vector4;
import h2d.Text;
import hxd.Key;
import h2d.RenderContext;
import kernel.game.Level;
import h2d.Tile;
import h2d.Bitmap;
import kernel.system.graphics.K2Sprite;
import kernel.system.KScene;

class Storymenu extends KScene {
	public static final BASE_GAME_WEEKS:Array<String> = [
		'tutorial',
		'week1',
		'week2',
		'week3',
		'week4',
		'week5',
		'week6',
		'week7',
		'weekend1',
		'sserafim'
	];

	var topBlack:Bitmap;
	var background:Bitmap;

	var lastSelection:Int = -1;
	var selection:Int = 0;

	var difficulty:Int = 0;
	var lastDifficulty:Int = -1;
	var currentDifficultyList:Array<String>;

	var levelSprites:Array<StoryItem>;
	var levelProps:Array<Array<StoryProp>>;
	var levelDesc:Text;
	var levelScore:Text;

	var difficultySprites:StringMap<K2Sprite>;
	var difficultyLeftArrow:K2Sprite;
	var difficultyRightArrow:K2Sprite;

	var desiredBackgroundColor:Vector4;

	var tracklist:Text;

	public function new() {
		super();

		final levelList:Array<Level> = Level.registry.entriesArray;
		levelList.sort((l0, l1) -> {
			return Util.sortDefaultThenAlphabetic(BASE_GAME_WEEKS, l0.id, l1.id);
		});

		levelSprites = [];
		levelProps = [];

		for (i => level in levelList) {
			final levelSpr = new StoryItem();
			levelSpr.data = level;
			levelSpr.loadTexture(Assets.rImages(level.data.asset).toTexture());
			addChild(levelSpr);

			levelSprites.push(levelSpr);
		}

		topBlack = new Bitmap(Tile.fromColor(0x000000, 1, 1, 1), this);
		topBlack.width = Kernel.WIDTH;
		topBlack.height = 56;

		background = new Bitmap(Tile.fromColor(0xFFFFFF, 1, 1, 1), this);
		background.y = 56;
		background.width = Kernel.WIDTH;
		background.height = 400;

		for (i => level in levelList) {
			var props = [];

			for (dataProp in [level.data.props.left, level.data.props.middle, level.data.props.right]) {
				if (dataProp == null) {
					props.push(null);
					continue;
				}

				final prop = new StoryProp();
				prop.frames = Assets.loadSparrowFrames(dataProp.asset);
				prop.data = dataProp;
				prop.animator.registerByPrefix("idle", "idle");
				prop.animator.play("idle");
				addChild(prop);

				props.push(prop);
			}
			levelProps.push(props);
		}

		final arrowFrames = Assets.loadSparrowFrames("ui/storymenu/arrows");

		difficultyLeftArrow = new K2Sprite();
		difficultyLeftArrow.frames = arrowFrames;
		difficultyLeftArrow.animator.registerByPrefix("idle", "leftIdle0", 24, false);
		difficultyLeftArrow.animator.registerByPrefix("confirm", "leftConfirm0", 24, false);
		difficultyLeftArrow.animator.play("idle");
		difficultyLeftArrow.setPosition(Kernel.WIDTH - 410, 480);
		addChild(difficultyLeftArrow);

		difficultyRightArrow = new K2Sprite();
		difficultyRightArrow.frames = arrowFrames;
		difficultyRightArrow.animator.registerByPrefix("idle", "rightIdle0", 24, false);
		difficultyRightArrow.animator.registerByPrefix("confirm", "rightConfirm0", 24, false);
		difficultyRightArrow.animator.play("idle");
		difficultyRightArrow.setPosition(Kernel.WIDTH - 35, difficultyLeftArrow.y);
		addChild(difficultyRightArrow);

		final difficulties = ["easy", "normal", "hard"];

		difficultySprites = new StringMap();

		for (diff in difficulties)
			addChild(getDifficultySprite(diff));

		tracklist = new Text(Assets.loadFont("VCR OSD Mono"));
		tracklist.text = "TRACKS";
		tracklist.textAlign = Center;
		tracklist.color = Vector4.fromColor(0xFFE55777);
		tracklist.setPosition((Kernel.WIDTH * .5) - (Kernel.WIDTH * 0.33), background.x + background.height + 100);
		addChild(tracklist);

		levelDesc = new Text(Assets.loadFont("VCR OSD Mono"));
		levelDesc.textAlign = Right;
		levelDesc.alpha = 0.7;
		levelDesc.setPosition(Kernel.WIDTH * 0.99, 10);
		addChild(levelDesc);

		levelScore = new Text(Assets.loadFont("VCR OSD Mono"));
		levelScore.text = "LEVEL SCORE: 0";
		levelScore.textAlign = Left;
		levelScore.alpha = 1;
		levelScore.setPosition(Kernel.WIDTH * 0.01, 10);
		addChild(levelScore);

		changeLevel(0);

		difficulty = Math.floor(currentDifficultyList.length * .5);
		changeDifficulty(difficulty);
	}

	override function sync(ctx:RenderContext) {
		super.sync(ctx);

		var levelSelectionDiff = 0;
		var diffSelectionDiff = 0;

		background.color.lerp(background.color, desiredBackgroundColor, 1 - Math.pow(1 - 0.25, hxd.Timer.dt * hxd.Timer.wantedFPS));

		if (Key.isPressed(Key.UP))
			levelSelectionDiff = -1;
		else if (Key.isPressed(Key.DOWN))
			levelSelectionDiff = 1;

		if (Key.isPressed(Key.LEFT))
			diffSelectionDiff = -1;
		else if (Key.isPressed(Key.RIGHT))
			diffSelectionDiff = 1;

		if (Key.isDown(Key.RIGHT))
			difficultyRightArrow.animator.play('confirm');
		else
			difficultyRightArrow.animator.play('idle');

		if (Key.isDown(Key.LEFT))
			difficultyLeftArrow.animator.play('confirm');
		else
			difficultyLeftArrow.animator.play('idle');

		if (levelSelectionDiff != 0)
			changeLevel(selection + levelSelectionDiff);

		if (diffSelectionDiff != 0)
			changeDifficulty(difficulty + diffSelectionDiff);

		for (i => levelSpr in levelSprites) {
			if (i == selection)
				levelSpr.targetY = 480;
			else if (i < selection)
				levelSpr.targetY = levelSprites[i + 1].targetY - Math.max(levelSpr.height + 20, 125);
			else
				levelSpr.targetY = levelSprites[i - 1].targetY + (levelSprites[i - 1].height + 20);

			levelSpr.x = (Kernel.WIDTH - levelSpr.width) * .5;
			levelSpr.y = hxd.Math.lerpTime(levelSpr.y, levelSpr.targetY, 0.2, hxd.Timer.dt);
		}
	}

	function getDifficultySprite(difficulty:String) {
		if (difficultySprites.exists(difficulty))
			return difficultySprites.get(difficulty);
		
		final spr = new K2Sprite();
		spr.loadTexture(Assets.rImages('ui/storymenu/difficulties/$difficulty.png').toTexture());
		spr.setPosition((difficultyLeftArrow.x + difficultyLeftArrow.frameWidth + difficultyRightArrow.x - spr.width) * .5, difficultyLeftArrow.y);

		difficultySprites.set(difficulty, spr);

		return spr;
	}

	function changeLevel(newSelection:Int) {
		this.selection = newSelection;

		if (selection < 0)
			selection = levelSprites.length - 1;
		if (selection >= levelSprites.length)
			selection = 0;

		tracklist.text = "TRACKS\n\n";

		levelDesc.text = levelSprites[selection].data.data.description;

		for (song in levelSprites[selection].data.data.songs)
			tracklist.text += '${song.toUpperCase()}\n';

		for (i => props in levelProps)
			for (j => prop in props) {
				if (prop == null)
					continue;
				if (i == selection) {
					prop.setPosition(prop.data.offsets.x + (Kernel.WIDTH * 0.25 * j), prop.data.offsets.y);
					prop.alpha = 1;
				} else {
					prop.alpha = 0;
				}
			}

		desiredBackgroundColor = Vector4.fromColor(Util.colorFromString(levelSprites[selection].data.data.background));
		desiredBackgroundColor.a = 1;

		currentDifficultyList = ['easy', 'normal', 'hard'];
		lastSelection = selection;
	}

	function changeDifficulty(newSelection:Int) {
		final delta = newSelection - difficulty;
		this.difficulty = newSelection;

		if (difficulty < 0)
			difficulty = currentDifficultyList.length - 1;
		if (difficulty >= currentDifficultyList.length)
			difficulty = 0;

		final currentDiff = currentDifficultyList[difficulty];
		for (diff => spr in difficultySprites) {
			final isCurrent = diff == currentDiff;
			spr.alpha = 0;

			if (!isCurrent)
				continue;

			final desiredY = difficultyLeftArrow.y + (difficultyLeftArrow.frameHeight - spr.height) * .5;

			spr.y = desiredY - 20;
			spr.alpha = 0.4;
			Actuate.tween(spr, 0.1, {y: desiredY, alpha: 1});
		}
	}
}

class StoryItem extends K2Sprite {
	public var data:Level;
	public var targetY:Float = 0;
}

class StoryProp extends K2Sprite {
	public var data:KLevelProp;
}
