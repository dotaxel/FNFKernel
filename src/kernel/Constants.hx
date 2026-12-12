package kernel;

class Constants {
	public static var NOTE_ANIM_PREFIXES:Array<String> = ['purple', 'blue', 'green', 'red'];

	public static var HOLD_BODY_ANIMS:Array<String> = ['purple hold piece', 'blue hold piece', 'green hold piece', 'red hold piece'];
	public static var HOLD_END_ANIMS:Array<String> = ['pruple end hold', 'blue hold end', 'green hold end', 'red hold end'];

	public static var STRUM_STATIC_ANIMS:Array<String> = ['arrowLEFT', 'arrowDOWN', 'arrowUP', 'arrowRIGHT'];
	public static var STRUM_PRESS_ANIMS:Array<String> = ['left press', 'down press', 'up press', 'right press'];
	public static var STRUM_CONFIRM_ANIMS:Array<String> = ['left confirm', 'down confirm', 'up confirm', 'right confirm'];

	public static var CHARACTER_ANIMATIONS:Array<String> = ['singLEFT', 'singDOWN', 'singUP', 'singRIGHT'];

	public static var LANE_COUNT:Int = 4;

	public static var HOLD_END_LENGTH:Int = 55;
	public static var HOLD_MOD_GRAIN:Float = 1.5;

	public static var MS_PER_PIXEL:Int = 1000;

	public static final NOTE_WIDTH = 160 * 0.7;
	public static final NOTE_SCALE = 0.7;

	public static final NOTE_ANIM_PREFIX:String = "n:";
	public static final HOLD_ANIM_BODY_PREFIX:String = "hb:";
	public static final HOLD_ANIM_END_PREFIX:String = "he:";
	public static final STRUM_ANIM_STATIC_PREFIX:String = "s:static";
	public static final STRUM_ANIM_PRESSED_PREFIX:String = "s:press";
	public static final STRUM_ANIM_CONFIRM_PREFIX:String = "s:confirm";

	// INPUT WINDOW AND MS STUFF
	public static final INPUT_HIT_WINDOW:Float = 0.160;
	public static final INPUT_HOLD_DROP_TRESHHOLD:Float = 0.160;

	// HEALTH AND SCORING
	public static final HEALTH_MAX:Float = 2.0;
	public static final HEALTH_STARTING:Float = HEALTH_MAX / 2.0;
	public static final HEALTH_MIN:Float = 0.0;

	public static final HEALTH_SICK_BONUS:Float = 1.5 / 100.0 * HEALTH_MAX;
	public static final HEALTH_GOOD_BONUS:Float = 0.75 / 100.0 * HEALTH_MAX;
	public static final HEALTH_BAD_BONUS:Float = 0.0 / 100.0 * HEALTH_MAX;
	public static final HEALTH_SHIT_BONUS:Float = -1.0 / 100.0 * HEALTH_MAX;

	public static final HEALTH_HOLD_BONUS_PER_SECOND:Float = 6.0 / 100.0 * HEALTH_MAX;

	public static final HEALTH_MISS_PENALTY:Float = -4.0 / 100.0 * HEALTH_MAX;
	public static final HEALTH_GHOST_MISS_PENALTY:Float = -4.0 / 100.0 * HEALTH_MAX;

	public static final HEALTH_HOLD_DROP_PENALTY_PER_SECOND:Float = 0 / 100.0 * HEALTH_MAX;
	public static final HEALTH_HOLD_DROP_PENALTY_MAX:Float = 0 / 100.0 * HEALTH_MAX;
}
