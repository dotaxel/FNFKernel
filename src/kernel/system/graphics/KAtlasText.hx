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
	casesAllowed:KATCases
}

enum KATCases {
	Both;
	Lower;
	Upper;
}

// adapted from Funkin
// TODO: alignments
class KAtlasText extends SpriteBatch {
	inline static var CHARACTER_WIDTH:Int = 30;
	inline static var LINE_HEIGHT:Int = 40;

	public var maxHeight:Float = 0;

	public var text(default, set):String = "";

	inline function set_text(value) {
		value ??= '';

		var caseValue:String = restrictCase(value);
		var caseText:String = restrictCase(this.text);

		this.text = value;
		if (caseText == caseValue)
			return value; // cancel redraw

		if (caseValue.indexOf(caseText) == 0) {
			// new text is just old text with additions at the end, append the difference
			appendTextCased(caseValue.substr(caseText.length));
			return this.text;
		}

		value = caseValue;

		clear();
		characters.resize(0);

		if (value == '')
			return this.text;

		appendTextCased(caseValue);
		return this.text;
	}

	public var letterSpacing:Float = 1;
	public var align:Align = Left;

	public var font(default, set):KAtlasTextFont;

	inline function set_font(newFont) {
		if (font != null && font.frames == newFont.frames)
			return this.font;

		spr.frames = newFont.frames;

		for (frame in newFont.frames.frames)
			maxHeight = Math.max(maxHeight, frame.height);

		this.tile = Tile.fromTexture(newFont.frames.getByIndex(0).getTexture());

		return this.font = newFont;
	}

	// var batches:IntMap<SpriteBatch>;
	var characters:Array<KATCharacter>;
	@:redirect(font.frames)
	var frames:KFrameCollection;

	@:redirect(spr.animator)
	var animator:KAnimator;
	var spr:KSpriteBase;

	public function new(font:KAtlasTextFont) {
		super(null);

		characters = [];
		spr = new KSpriteBase();

		this.font = font;
	}

	// from VSlice AtlasText
	function restrictCase(str:String):String {
		return switch (font.casesAllowed) {
			case Both:
				str;
			case Lower:
				return str.toLowerCase();
			case Upper:
				return str.toUpperCase();
		}
	}

	function appendTextCased(str:String):Void {
		var charCount:Int = characters.length;
		var xPos:Float = 0;
		var yPos:Float = 0;

		if (charCount == -1) {
			charCount = 0;
		} else if (charCount > 0) {
			var lastChar:KATCharacter = characters[charCount - 1];
			xPos = lastChar.x + lastChar.width - x;
			yPos = lastChar.y + lastChar.height - maxHeight - y;
		}

		for (splitStr in str.split('')) {
			switch (splitStr) {
				case ' ':
					xPos += 40;
				case '\n':
					xPos = 0;
					yPos += maxHeight;
				case char:
					final prefix = KATCharacter.charPrefix(char);
					if (!animator.animations.exists(prefix))
						animator.registerByPrefix(prefix, prefix);

					animator.play(prefix);
					@:privateAccess
					spr._render();

					final uv = @:privateAccess spr._renderRect;

					var charSprite:KATCharacter;
					charSprite = new KATCharacter(tile.sub(uv.x, uv.y, uv.width, uv.height));
					charSprite.x = xPos;
					charSprite.y = yPos + maxHeight - charSprite.height;
					charSprite.char = prefix;
					charSprite.frames = animator.animations.get(prefix);
					add(charSprite);

					characters.push(charSprite);

					xPos += charSprite.width;
					charCount++;
			}
		}
	}
}

class KATCharacter extends BatchElement {
	public var char:String;
	public var frames:IKClip;
	public var frameIndex:Int = 0;

	@:reference(@:privateAccess t.width)
	public var width:Float;
	@:reference(@:privateAccess t.height)
	public var height:Float;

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
