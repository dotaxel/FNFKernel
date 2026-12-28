package kernel.game.components;

enum abstract GameJudgement(String) to String {
	var SICK:GameJudgement = "sick";
	var GOOD:GameJudgement = "good";
	var BAD:GameJudgement = "bad";
	var SHIT:GameJudgement = "shit";
	var MISS:GameJudgement = "miss";

	public static inline function Custom(v):GameJudgement {
		return cast v;
	}
}

class GameJudge {
	public var score:Float;

	public var combo:Int;
	public var maxCombo:Int;

	@:redirect(noteHits + noteMisses)
	public var noteTotalHits:Int;

	public var noteHits:Int;
	public var noteMisses:Int;

	public function new() {}

	public function scoreHoldTick():Void {
		this.score += SCORE_HOLD_BONUS_PER_SECOND * hxd.Timer.dt;
	}

	public function healthForHoldTick():Float {
		return Constants.HEALTH_HOLD_BONUS_PER_SECOND * hxd.Timer.dt;
	}

	public function scoreHoldDrop(remain:Float):Void {
		this.score += SCORE_HOLD_DROP_PENALTY_PER_SECOND * remain;
	}

	public function healthForHoldDrop(remain:Float):Float {
		var healthChangeUncapped = remain * Constants.HEALTH_HOLD_DROP_PENALTY_PER_SECOND;
		var healthChange = hxd.Math.clamp(healthChangeUncapped, Constants.HEALTH_HOLD_DROP_PENALTY_MAX, 0);
		return healthChange;
	}

	public function scoreHit(diff:Float):Void {
		var absTiming:Float = Math.abs(diff);

		final score = switch (absTiming) {
			case(_ > MISS_THRESHOLD) => true:
				MISS_SCORE;
			case(_ < PERFECT_THRESHOLD) => true:
				MAX_SCORE;
			default:
				var factor:Float = 1.0 - (1.0 / (1.0 + Math.exp(-SCORING_SLOPE * (absTiming - SCORING_OFFSET))));
				var score:Int = Std.int(MAX_SCORE * factor + MIN_SCORE);

				score;
		}

		this.score += score;
	}

	public function scoreMiss(diff:Float):Void {
		this.score += MISS_SCORE;
	}

	public function judgementFor(diff:Float):GameJudgement {
		var absTiming:Float = Math.abs(diff);

		return switch (absTiming) {
			case(_ <= SICK_THRESHOLD) => true:
				SICK;
			case(_ <= GOOD_THRESHOLD) => true:
				GOOD;
			case(_ <= BAD_THRESHOLD) => true:
				BAD;
			case(_ <= SHIT_THRESHOLD) => true:
				SHIT;
			default:
				MISS;
		}
	}

	public function healthForJudgement(judgement:GameJudgement) {
		return switch (judgement) {
			case SICK:
				Constants.HEALTH_SICK_BONUS;
			case GOOD:
				Constants.HEALTH_GOOD_BONUS;
			case BAD:
				Constants.HEALTH_BAD_BONUS;
			case SHIT:
				Constants.HEALTH_SHIT_BONUS;
			case MISS:
				Constants.HEALTH_MISS_PENALTY;
		}
	}

	public function updateCombo(judgement:GameJudgement) {
		final isBreak = switch (judgement) {
			case SICK:
				JUDGEMENT_SICK_COMBO_BREAK;
			case GOOD:
				JUDGEMENT_GOOD_COMBO_BREAK;
			case BAD:
				JUDGEMENT_BAD_COMBO_BREAK;
			case SHIT:
				JUDGEMENT_SHIT_COMBO_BREAK;
			case MISS:
				true;
		}

		if (isBreak)
			combo = 0;
		else
			combo++;

		if (combo > maxCombo)
			maxCombo = combo;
	}

	// todo: store this in a data format?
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

	public static final PERFECT_THRESHOLD:Float = 5.0;
	public static final MISS_THRESHOLD:Float = 160.0;
	public static final KILLER_THRESHOLD:Float = 12.5;
	public static final SICK_THRESHOLD:Float = 45.0;
	public static final GOOD_THRESHOLD:Float = 90.0;
	public static final BAD_THRESHOLD:Float = 135.0;
	public static final SHIT_THRESHOLD:Float = 160.0;
}
