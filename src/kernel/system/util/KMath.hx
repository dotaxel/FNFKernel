package kernel.system.util;

import hxd.Math as HMath;

@:publicFields
class KMath {
	inline static function matchOrthoZ(fovY:Float)
		return Kernel.HHEIGHT / Math.tan(HMath.degToRad(fovY * .5));

	inline static function zoomToZ(zoom:Float, baseZ:Float)
		return baseZ / Math.max(0.0001, zoom);

	inline static function zoomToOffsetZ(zoom:Float, baseZ:Float)
		return zoomToZ(zoom, baseZ) - baseZ;

	inline static function scaleNum(x:Float, l1:Float, h1:Float, l2:Float, h2:Float) {
		return (((x) - (l1)) * ((h2) - (l2)) / ((h1) - (l1)) + (l2));
	}

	// https://stackoverflow.com/questions/26342823/implementation-of-fmod-function
	inline static function truncate(x:Float) {
		return x < 0 ? -Math.floor(-x) : Math.floor(x);
	}

	inline static function fmod(x:Float, y:Float):Float {
		return x - truncate(x / y) * y;
	}

	inline static function quantize(f:Float, fRoundInterval:Float):Float {
		return Std.int((f + fRoundInterval / 2) / fRoundInterval) * fRoundInterval;
	}
}
