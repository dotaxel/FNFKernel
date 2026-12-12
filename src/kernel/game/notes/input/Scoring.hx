package kernel.game.notes.input;

// all this comes from vslice
class Scoring {
	public static final SCORE_GHOST_MISS_PENALTY:Float = -10.0;
	public static final SCORE_HOLD_BONUS_PER_SECOND:Float = 250.0;
	public static final SCORE_HOLD_DROP_PENALTY_PER_SECOND:Float = -125.0;

	public static final JUDGEMENT_SICK_COMBO_BREAK:Bool = false;
	public static final JUDGEMENT_GOOD_COMBO_BREAK:Bool = false;
	public static final JUDGEMENT_BAD_COMBO_BREAK:Bool = true;
	public static final JUDGEMENT_SHIT_COMBO_BREAK:Bool = true;

	public static final MIN_SCORE:Float = 9.0;
	public static final MAX_SCORE:Int = 500;
	public static final MISS_SCORE:Int = -100;

	public static final SCORING_OFFSET:Float = 54.99;
	public static final SCORING_SLOPE:Float = 0.080;

	public static final PERFECT_THRESHOLD:Float = 5.0; // 5ms
	public static final MISS_THRESHOLD:Float = 160.0;
	public static final KILLER_THRESHOLD:Float = 12.5;
	public static final SICK_THRESHOLD:Float = 45.0;
	public static final GOOD_THRESHOLD:Float = 90.0;
	public static final BAD_THRESHOLD:Float = 135.0;
	public static final SHIT_THRESHOLD:Float = 160.0;

	public static function scoreNote(msTiming:Float):Int {
		var absTiming:Float = Math.abs(msTiming);

		return switch (absTiming) {
			case(_ > MISS_THRESHOLD) => true:
				MISS_SCORE;
			case(_ < PERFECT_THRESHOLD) => true:
				MAX_SCORE;
			default:
				var factor:Float = 1.0 - (1.0 / (1.0 + Math.exp(-SCORING_SLOPE * (absTiming - SCORING_OFFSET))));
				var score:Int = Std.int(MAX_SCORE * factor + MIN_SCORE);

				score;
		}
	}

	public static function getMissScore():Int {
		return MISS_SCORE;
	}

	public static function judgeNote(msTiming:Float):String {
		var absTiming:Float = Math.abs(msTiming);

		return switch (absTiming) {
			case(_ <= SICK_THRESHOLD) => true:
				'sick';
			case(_ <= GOOD_THRESHOLD) => true:
				'good';
			case(_ <= BAD_THRESHOLD) => true:
				'bad';
			case(_ <= SHIT_THRESHOLD) => true:
				'shit';
			default:
				'miss';
		}
	}
}
