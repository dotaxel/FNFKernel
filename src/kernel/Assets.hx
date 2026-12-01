package kernel;

import haxe.io.Path;
import hxd.res.BitmapFont;
import h2d.Font;
import hxd.Res;
import hxd.res.Any;

using StringTools;

@:keep
@:publicFields
class Assets
{
    static function resolve(path:String)
    {
        if (exists(path))
            return Res.load(path);
        return null;
    }

    static function exists(path:String)
    {
        return Res.loader.fs.exists(path);
    }

    static function pImages(path:String)
    {
        return resolve('images/$path');
    }

    static function pSongs(path:String)
    {
        return resolve('songs/$path');
    }

    static function pData(path:String)
    {
        return resolve('data/$path');
    }

    static function loadFont(name:String):Font
    {
        return new BitmapFont(resolve('fonts/$name.fnt').entry).toFont();
    }
}