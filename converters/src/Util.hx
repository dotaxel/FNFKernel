package;

import haxe.Json;
import haxe.ds.Either;
import sys.FileSystem;
import sys.io.File;
import hxjsonast.Json as JsonAst;
import hxjsonast.Tools;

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

	static function cleanPath(ss:String):String {
		var s = ss.trim();
		if (s.startsWith('"') && s.endsWith('"') && s.length >= 2) {
			s = s.substr(1, s.length - 2);
		}
		return s.trim();
	}

	// vslice shit
	public static function parseEitherFloatOrFloats(json:hxjsonast.Json, name:String):Null<Either<Float, Array<Float>>> {
		switch (json.value) {
			case JNumber(f):
				return Either.Left(Std.parseFloat(f));
			case JArray(fields):
				return Either.Right(fields.map((field) -> cast Tools.getValue(field)));
			default:
				throw 'Expected property $name to be one or multiple floats, but it was ${json.value}.';
		}
	}

	public static function writeEitherFloatOrFloats(value:Null<Either<Float, Array<Float>>>):String {
		switch (value) {
			case null:
				return '${1.0}';
			case Left(inner):
				return '$inner';
			case Right(inner):
				// Is this cheating? Yes. Do I care? No.
				return Json.stringify(inner);
		}
	}
}
