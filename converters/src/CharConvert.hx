package;

import haxe.Json;
import sys.io.File;
import InputFormats;
import OutputFormats;

using StringTools;

enum abstract CharInputType(Int) from Int {
	public var PSYCH:CharInputType = 0;
	public var VSLICE:CharInputType = 1;
}

class CharConvert {
	public function new() {
		var inputConvert:CharInputType = Util.inputNumber("formato? (0 = psych, 1 = vslice)", (_) -> _ >= 0 && _ <= 1);
		var content = Util.inputFile("arrastra el archivo");

		var output:KCharacterData = null;

		switch (inputConvert) {
			case PSYCH:
				var inputFmt:PsychCharacter = cast Json.parse(content);
				output = {
					name: "",

					scale: inputFmt.scale,
					flip: inputFmt.flip_x,
					antialiasing: !inputFmt.no_antialiasing,

					positionOffsets: inputFmt.position,
					cameraOffsets: inputFmt.camera_position,

					animations: [],
					assets: []
				};

				for (psychAsset in inputFmt.image.split(',')) {
					output.assets.push({
						path: psychAsset.trim().replace("characters/", ""),
						type: SPARROW
					});
				}
				for (psychAnim in inputFmt.animations) {
					output.animations.push({
						name: psychAnim.anim,
						prefix: psychAnim.name,
						indices: (psychAnim.indices != null && psychAnim.indices.length > 0) ? psychAnim.indices : null,
						fps: psychAnim.fps,
						loop: psychAnim.loop,
						offsets: psychAnim.offsets
					});
				}

			case VSLICE:
		}

		File.saveContent(Sys.getCwd() + '/char_output.json', Json.stringify(output));
	}
}
