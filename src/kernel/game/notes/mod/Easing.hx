package kernel.game.notes.mod;

// from mirin template
// TODO: flip, blend
class Easing {
	static inline var PI = 3.141592653589793;

	public static function bounce(t:Float):Float
		return 4 * t * (1 - t);

	public static function tri(t:Float):Float
		return 1 - Math.abs(2 * t - 1);

	public static function bell(t:Float):Float
		return inOutQuint(tri(t));

	public static function pop(t:Float):Float
		return 3.5 * (1 - t) * (1 - t) * Math.sqrt(t);

	public static function tap(t:Float):Float
		return 3.5 * t * t * Math.sqrt(1 - t);

	public static function pulse(t:Float):Float
		return t < 0.5 ? tap(t * 2) : -pop(t * 2 - 1);

	public static function spike(t:Float):Float
		return Math.exp(-10 * Math.abs(2 * t - 1));

	public static function inverse(t:Float):Float
		return t * t * (1 - t) * (1 - t) / (0.5 - t);

	public static function popElastic(t:Float, damp:Float = 1.4, count:Float = 6):Float
		return (Math.pow(1000, -Math.pow(t, damp)) - 0.001) * Math.sin(count * PI * t);

	public static function tapElastic(t:Float, damp:Float = 1.4, count:Float = 6):Float
		return (Math.pow(1000, -Math.pow(1 - t, damp)) - 0.001) * Math.sin(count * PI * (1 - t));

	public static function pulseElastic(t:Float, damp:Float = 1.4, count:Float = 6):Float
		return t < 0.5 ? tapElastic(t * 2, damp, count) : -popElastic(t * 2 - 1, damp, count);

	public static function impulse(t:Float, damp:Float = 0.9):Float {
		t = Math.pow(t, damp);
		return t * (Math.pow(1000, -t) - 0.001) * 18.6;
	}

	public static function instant(t:Float):Float
		return 1;

	public static function linear(t:Float):Float
		return t;

	public static function inQuad(t:Float):Float
		return t * t;

	public static function outQuad(t:Float):Float
		return -t * (t - 2);

	public static function inOutQuad(t:Float):Float {
		t *= 2;
		return t < 1 ? 0.5 * Math.pow(t, 2) : 1 - 0.5 * Math.pow(2 - t, 2);
	}

	public static function outInQuad(t:Float):Float {
		t *= 2;
		return t < 1 ? 0.5 - 0.5 * Math.pow(1 - t, 2) : 0.5 + 0.5 * Math.pow(t - 1, 2);
	}

	public static function inCubic(t:Float):Float
		return t * t * t;

	public static function outCubic(t:Float):Float
		return 1 - Math.pow(1 - t, 3);

	public static function inOutCubic(t:Float):Float {
		t *= 2;
		return t < 1 ? 0.5 * Math.pow(t, 3) : 1 - 0.5 * Math.pow(2 - t, 3);
	}

	public static function outInCubic(t:Float):Float {
		t *= 2;
		return t < 1 ? 0.5 - 0.5 * Math.pow(1 - t, 3) : 0.5 + 0.5 * Math.pow(t - 1, 3);
	}

	public static function inQuart(t:Float):Float
		return t * t * t * t;

	public static function outQuart(t:Float):Float
		return 1 - Math.pow(1 - t, 4);

	public static function inOutQuart(t:Float):Float {
		t *= 2;
		return t < 1 ? 0.5 * Math.pow(t, 4) : 1 - 0.5 * Math.pow(2 - t, 4);
	}

	public static function outInQuart(t:Float):Float {
		t *= 2;
		return t < 1 ? 0.5 - 0.5 * Math.pow(1 - t, 4) : 0.5 + 0.5 * Math.pow(t - 1, 4);
	}

	public static function inQuint(t:Float):Float
		return Math.pow(t, 5);

	public static function outQuint(t:Float):Float
		return 1 - Math.pow(1 - t, 5);

	public static function inOutQuint(t:Float):Float {
		t *= 2;
		return t < 1 ? 0.5 * Math.pow(t, 5) : 1 - 0.5 * Math.pow(2 - t, 5);
	}

	public static function outInQuint(t:Float):Float {
		t *= 2;
		return t < 1 ? 0.5 - 0.5 * Math.pow(1 - t, 5) : 0.5 + 0.5 * Math.pow(t - 1, 5);
	}

	public static function inExpo(t:Float):Float
		return Math.pow(1000, t - 1) - 0.001;

	public static function outExpo(t:Float):Float
		return 1.001 - Math.pow(1000, -t);

	public static function inOutExpo(t:Float):Float {
		t *= 2;
		return t < 1 ? 0.5 * Math.pow(1000, t - 1) - 0.0005 : 1.0005 - 0.5 * Math.pow(1000, 1 - t);
	}

	public static function outInExpo(t:Float):Float
		return t < 0.5 ? outExpo(t * 2) * 0.5 : inExpo(t * 2 - 1) * 0.5 + 0.5;

	public static function inCirc(t:Float):Float
		return 1 - Math.sqrt(1 - t * t);

	public static function outCirc(t:Float):Float
		return Math.sqrt(-t * t + 2 * t);

	public static function inOutCirc(t:Float):Float {
		t *= 2;
		if (t < 1)
			return 0.5 - 0.5 * Math.sqrt(1 - t * t);
		t -= 2;
		return 0.5 + 0.5 * Math.sqrt(1 - t * t);
	}

	public static function outInCirc(t:Float):Float
		return t < 0.5 ? outCirc(t * 2) * 0.5 : inCirc(t * 2 - 1) * 0.5 + 0.5;

	public static function outBounce(t:Float):Float {
		if (t < 1 / 2.75)
			return 7.5625 * t * t;
		if (t < 2 / 2.75) {
			t -= 1.5 / 2.75;
			return 7.5625 * t * t + 0.75;
		}
		if (t < 2.5 / 2.75) {
			t -= 2.25 / 2.75;
			return 7.5625 * t * t + 0.9375;
		}
		t -= 2.625 / 2.75;
		return 7.5625 * t * t + 0.984375;
	}

	public static function inBounce(t:Float):Float
		return 1 - outBounce(1 - t);

	public static function inOutBounce(t:Float):Float
		return t < 0.5 ? inBounce(t * 2) * 0.5 : outBounce(t * 2 - 1) * 0.5 + 0.5;

	public static function outInBounce(t:Float):Float
		return t < 0.5 ? outBounce(t * 2) * 0.5 : inBounce(t * 2 - 1) * 0.5 + 0.5;

	public static function inSine(t:Float):Float
		return 1 - Math.cos(t * (PI * 0.5));

	public static function outSine(t:Float):Float
		return Math.sin(t * (PI * 0.5));

	public static function inOutSine(t:Float):Float
		return 0.5 - 0.5 * Math.cos(t * PI);

	public static function outInSine(t:Float):Float
		return t < 0.5 ? outSine(t * 2) * 0.5 : inSine(t * 2 - 1) * 0.5 + 0.5;

	public static function outElastic(t:Float, a:Float = 1, p:Float = 0.3):Float
		return a * Math.pow(2, -10 * t) * Math.sin((t - p / (2 * PI) * Math.asin(1 / a)) * 2 * PI / p) + 1;

	public static function inElastic(t:Float, a:Float = 1, p:Float = 0.3):Float
		return 1 - outElastic(1 - t, a, p);

	public static function inOutElastic(t:Float, a:Float = 1, p:Float = 0.3):Float
		return t < 0.5 ? 0.5 * inElastic(t * 2, a, p) : 0.5 + 0.5 * outElastic(t * 2 - 1, a, p);

	public static function outInElastic(t:Float, a:Float = 1, p:Float = 0.3):Float
		return t < 0.5 ? 0.5 * outElastic(t * 2, a, p) : 0.5 + 0.5 * inElastic(t * 2 - 1, a, p);

	static function inBackInternal(t:Float, a:Float) {
		return t * t * (a * t + t - a);
	}

	static function outBackInternal(t:Float, a:Float) {
		t = t - 1;
		return t * t * ((a + 1) * t + a) + 1;
	}

	static function inOutBackInternal(t:Float, a:Float):Float {
		return t < 0.5 ? 0.5 * inBackInternal(t * 2, a) : 0.5 + 0.5 * outBackInternal(t * 2 - 1, a);
	}

	static function outInBackInternal(t:Float, a:Float):Float {
		return t < 0.5 ? 0.5 * outBackInternal(t * 2, a) : 0.5 + 0.5 * inBackInternal(t * 2 - 1, a);
	}

	public static function inBack(t:Float)
		return inBackInternal(t, 1.70158);

	public static function outBack(t:Float)
		return outBackInternal(t, 1.70158);

	public static function inOutBack(t:Float)
		return inOutBackInternal(t, 1.70158);

	public static function outInBack(t:Float)
		return outInBackInternal(t, 1.70158);
}
