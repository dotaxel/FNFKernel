package kernel.game.notes.input;

// temporal
// all this comes from vslice
class Scoring {
	/**
	 * The player's maximum health.
	 * If the player is at this value, they can't gain any more health.
	 */
	public static final HEALTH_MAX:Float = 2.0;

	/**
	 * The player's starting health.
	 */
	public static final HEALTH_STARTING:Float = HEALTH_MAX / 2.0;

	/**
	 * The player's minimum health.
	 * If the player is at or below this value, they lose.
	 */
	public static final HEALTH_MIN:Float = 0.0;

	/**
	 * The amount of health the player gains when hitting a note with the KILLER rating.
	 */
	public static final HEALTH_KILLER_BONUS:Float = 2.0 / 100.0 * HEALTH_MAX; // +2.0%

	/**
	 * The amount of health the player gains when hitting a note with the SICK rating.
	 */
	public static final HEALTH_SICK_BONUS:Float = 1.5 / 100.0 * HEALTH_MAX; // +1.0%

	/**
	 * The amount of health the player gains when hitting a note with the GOOD rating.
	 */
	public static final HEALTH_GOOD_BONUS:Float = 0.75 / 100.0 * HEALTH_MAX; // +0.75%

	/**
	 * The amount of health the player gains when hitting a note with the BAD rating.
	 */
	public static final HEALTH_BAD_BONUS:Float = 0.0 / 100.0 * HEALTH_MAX; // +0.0%

	/**
	 * The amount of health the player gains when hitting a note with the SHIT rating.
	 * If negative, the player will actually lose health.
	 */
	public static final HEALTH_SHIT_BONUS:Float = -1.0 / 100.0 * HEALTH_MAX;

	/**
	 * The amount of health the player gains, while holding a hold note, per second.
	 */
	public static final HEALTH_HOLD_BONUS_PER_SECOND:Float = 6.0 / 100.0 * HEALTH_MAX; // +6.0% / second

	/**
	 * The amount of health the player loses upon missing a note.
	 */
	public static final HEALTH_MISS_PENALTY:Float = -4.0 / 100.0 * HEALTH_MAX;

	/**
	 * The amount of health the player loses upon pressing a key when no note is there.
	 */
	public static final HEALTH_GHOST_MISS_PENALTY:Float = -4.0 / 100.0 * HEALTH_MAX;

	/**
	 * The amount of health the player loses upon letting go of a hold note, per second remaining.
	 */
	public static final HEALTH_HOLD_DROP_PENALTY_PER_SECOND:Float = 0 / 100.0 * HEALTH_MAX; // -4.5% / second

	/**
	 * The maximum amount of health the player can lose upon letting go of a hold note.
	 */
	public static final HEALTH_HOLD_DROP_PENALTY_MAX:Float = 0 / 100.0 * HEALTH_MAX;

	/**
	 * The amount of health the player loses upon hitting a mine.
	 */
	public static final HEALTH_MINE_PENALTY:Float = -15.0 / 100.0 * HEALTH_MAX;

	/**
	 * SCORE VALUES
	 */
	// ==============================

	/**
	 * The amount of score the player loses for pressing a key when no note is there.
	 */
	public static final SCORE_GHOST_MISS_PENALTY:Float = -10.0;

	/**
	 * The amount of score the player gains for every second they hold a hold note.
	 * A fraction of this value is granted every frame.
	 */
	public static final SCORE_HOLD_BONUS_PER_SECOND:Float = 250.0;

	/**
	 * The amount of score the player loses upon letting go of a hold note, per second remaining.
	 */
	public static final SCORE_HOLD_DROP_PENALTY_PER_SECOND:Float = -125.0;

	/**
	 * The minimum amount of the hold note, in milliseconds, before the player gets penalized for letting go of it early.
	 */
	public static final HOLD_DROP_PENALTY_THRESHOLD_MS:Float = 160.0;

	/**
	 * Whether a `KILLER` judgement results in a combo break.
	 */
	public static final JUDGEMENT_KILLER_COMBO_BREAK:Bool = false;

	/**
	 * Whether a `SICK` judgement results in a combo break.
	 */
	public static final JUDGEMENT_SICK_COMBO_BREAK:Bool = false;

	/**
	 * Whether a `GOOD` judgement results in a combo break.
	 */
	public static final JUDGEMENT_GOOD_COMBO_BREAK:Bool = false;

	/**
	 * Whether a `BAD` judgement results in a combo break.
	 */
	public static final JUDGEMENT_BAD_COMBO_BREAK:Bool = true;

	/**
	 * Whether a `SHIT` judgement results in a combo break.
	 */
	public static final JUDGEMENT_SHIT_COMBO_BREAK:Bool = true;

	/**
	 * The maximum score a note can receive.
	 */
	public static final PBOT1_MAX_SCORE:Int = 500;

	/**
	 * The offset of the sigmoid curve for the scoring function.
	 */
	public static final PBOT1_SCORING_OFFSET:Float = 54.99;

	/**
	 * The slope of the sigmoid curve for the scoring function.
	 */
	public static final PBOT1_SCORING_SLOPE:Float = 0.080;

	/**
	 * The minimum score a note can receive while still being considered a hit.
	 */
	public static final PBOT1_MIN_SCORE:Float = 9.0;

	/**
	 * The score a note receives when it is missed.
	 */
	public static final PBOT1_MISS_SCORE:Int = -100;

	/**
	 * The threshold at which a note hit is considered perfect and always given the max score.
	 */
	public static final PBOT1_PERFECT_THRESHOLD:Float = 5.0; // 5ms

	/**
	 * The threshold at which a note hit is considered missed.
	 * `160ms`
	 */
	public static final PBOT1_MISS_THRESHOLD:Float = 160.0;

	/**
	 * The time within which a note is considered to have been hit with the Killer judgement.
	 * `~7.5% of the hit window, or 12.5ms`
	 */
	public static final PBOT1_KILLER_THRESHOLD:Float = 12.5;

	/**
	 * The time within which a note is considered to have been hit with the Sick judgement.
	 * `~25% of the hit window, or 45ms`
	 */
	public static final PBOT1_SICK_THRESHOLD:Float = 45.0;

	/**
	 * The time within which a note is considered to have been hit with the Good judgement.
	 * `~55% of the hit window, or 90ms`
	 */
	public static final PBOT1_GOOD_THRESHOLD:Float = 90.0;

	/**
	 * The time within which a note is considered to have been hit with the Bad judgement.
	 * `~85% of the hit window, or 135ms`
	 */
	public static final PBOT1_BAD_THRESHOLD:Float = 135.0;

	/**
	 * The time within which a note is considered to have been hit with the Shit judgement.
	 * `100% of the hit window, or 160ms`
	 */
	public static final PBOT1_SHIT_THRESHOLD:Float = 160.0;

	public static function scoreNote(msTiming:Float):Int {
		var absTiming:Float = Math.abs(msTiming);

		return switch (absTiming) {
			case(_ > PBOT1_MISS_THRESHOLD) => true:
				PBOT1_MISS_SCORE;
			case(_ < PBOT1_PERFECT_THRESHOLD) => true:
				PBOT1_MAX_SCORE;
			default:
				// Fancy equation.
				var factor:Float = 1.0 - (1.0 / (1.0 + Math.exp(-PBOT1_SCORING_SLOPE * (absTiming - PBOT1_SCORING_OFFSET))));

				var score:Int = Std.int(PBOT1_MAX_SCORE * factor + PBOT1_MIN_SCORE);

				score;
		}
	}

	public static function getMissScore():Int {
		return PBOT1_MISS_SCORE;
	}

	public static function judgeNote(msTiming:Float):String {
		var absTiming:Float = Math.abs(msTiming);

		return switch (absTiming) {
			// case(_ <= PBOT1_KILLER_THRESHOLD) => true:
			//   'killer';
			case(_ <= PBOT1_SICK_THRESHOLD) => true:
				'sick';
			case(_ <= PBOT1_GOOD_THRESHOLD) => true:
				'good';
			case(_ <= PBOT1_BAD_THRESHOLD) => true:
				'bad';
			case(_ <= PBOT1_SHIT_THRESHOLD) => true:
				'shit';
			default:
				'miss';
		}
	}
}
