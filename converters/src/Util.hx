package;

import sys.FileSystem;
import sys.io.File;

using StringTools;

class Util {
	public static function inputNumber(msg:String, rule:Int->Bool, error:String = "invalido") {
		var input = -1;
		while (true) {
			Sys.print('$msg: ');
			var sdinInp = Std.parseInt(Sys.stdin().readLine());

			if (!Math.isNaN(sdinInp) && rule(sdinInp)) {
				input = sdinInp;
				break;
			} else {
				Sys.println(error);
			}
		}
		return input;
	}

	public static function inputFile(msg:String, error:String = "invalido"):String {
		var input = null;
		while (true) {
			Sys.print('$msg: ');
			var sdinInp = cleanPath(Sys.stdin().readLine());

			if (FileSystem.exists(sdinInp)) {
				input = File.getContent(sdinInp);
				break;
			} else {
				Sys.println(error);
			}
		}
		return input;
	}

	static function cleanPath(raw:String):String {
			var s = raw.trim();
			if (s.startsWith('"') && s.endsWith('"') && s.length >= 2) {
				s = s.substr(1, s.length - 2);
			}
			return s.trim();
		}
}
