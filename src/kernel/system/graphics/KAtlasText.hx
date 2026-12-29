package kernel.system.graphics;

import h2d.Text;
import kernel.system.anim.IKClip;
import haxe.ds.IntMap;
import h2d.Object;
import h2d.Tile;
import h2d.SpriteBatch;
import kernel.system.anim.KAnimator;
import kernel.system.anim.KFrameCollection;

typedef KAtlasTextFont = {
	frames:KFrameCollection,
	allowCases:Bool
}

// adapted from Funkin
class KAtlasText extends SpriteBatch {
	inline static var CHARACTER_WIDTH:Int = 30;
	inline static var LINE_HEIGHT:Int = 40;

	public var text(default, set):String;

	public function set_text(newText) {
		if (newText != this.text) {
			regenText(newText);
		}

		return this.text = newText;
	}

	public var letterSpacing:Float = 1;
	public var align:Align = Left;

	// var batches:IntMap<SpriteBatch>;
	var characters:Array<KATCharacter>;
	var frames:KFrameCollection;

	@:redirect(spr.animator)
	var animator:KAnimator;
	var spr:KSpriteBase;

	var font:KAtlasTextFont;

	public function new(font:KAtlasTextFont) {
		this.font = font;
		this.frames = font.frames;

		characters = [];

		spr = new KSpriteBase();
		spr.frames = frames;

		super(Tile.fromTexture(frames.getByIndex(0).getTexture()));
	}

	public function regenText(text:String) {
		characters.resize(0);

		for (i => char in text.split("")) {
			final isSpace = char == " ";

			var character:BatchElement = null;

			if (!isSpace) {
				final prefix = KATCharacter.charPrefix(char);
				if (!animator.animations.exists(prefix))
					animator.registerByPrefix(prefix, prefix);

				characters.push({
					char: prefix,
					frames: animator.animations.get(prefix),
					frameIndex: 0
				});
				animator.play(prefix);

				@:privateAccess
				spr._render();

				final uv = @:privateAccess spr._renderRect;

				var elem:BatchElement = new BatchElement(tile.sub(uv.x, uv.y, uv.width, uv.height));
                elem.x += -elem.t.width * .5 + CHARACTER_WIDTH * (0.5 + i);
                elem.y = LINE_HEIGHT - elem.t.height;
                add(elem);
			}

		}
	}
}

@:structInit
class KATCharacter {
	public var char:String;
	public var frames:IKClip;
	public var frameIndex:Int;

	inline public static function charPrefix(char:String):String {
		return switch (char) {
			case '&':
				return '-andpersand-';
			case '😠':
				'-angry faic-'; // TODO: Do multi-flag characters work?
			case "'":
				'-apostraphie-';
			case '\\':
				'-back slash-';
			case ',':
				'-comma-';
			case '-':
				'-dash-';
			case '↓':
				'-down arrow-'; // U+2193
			case '”':
				'-end quote-'; // U+0022
			case '!':
				'-exclamation point-'; // U+0021
			case '/':
				'-forward slash-'; // U+002F
			case '>':
				'-greater than-'; // U+003E
			case '♥':
				'-heart-'; // U+2665
			case '♡':
				'-heart-';
			case '←':
				'-left arrow-'; // U+2190
			case '<':
				'-less than-'; // U+003C
			case '*':
				'-multiply x-';
			case '.':
				'-period-'; // U+002E
			case '?':
				'-question mark-';
			case '→':
				'-right arrow-'; // U+2192
			case '“':
				'-start quote-';
			case '↑':
				'-up arrow-'; // U+2191

			// Default to getting the character itself.
			default:
				char;
		}
	}
}
