package kernel.system.util;

import hxd.Math as HMath;

@:publicFields
class KMath {
    inline static function matchOrthoZ(fovY:Float)
        return Main.HHEIGHT / Math.tan(HMath.degToRad(fovY * .5));
}