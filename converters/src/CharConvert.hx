package;

import haxe.Json;
import sys.io.File;
import InputFormats;
import OutputFormats;
import json2object.JsonParser;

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
		var writer = new json2object.JsonWriter<KCharacterData>(true);

		switch (inputConvert) {
			case PSYCH:
				var inputFmt:PsychCharacter = cast Json.parse(content);
				output = {
					name: "",

					scale: inputFmt.scale,
					flip: inputFmt.flip_x,
					antialiasing: !inputFmt.no_antialiasing,

					position: {
						x: inputFmt.position[0],
						y: inputFmt.position[1],
					},
					cameraOffsets: {
						x: inputFmt.camera_position[0],
						y: inputFmt.camera_position[1],
					},

					animations: [],
					frames: {
						type: SPARROW,
						assets: []
					}
				};

				for (psychAsset in inputFmt.image.split(',')) {
					output.frames.assets.push(psychAsset.trim());
				}
				for (psychAnim in inputFmt.animations) {
					output.animations.push({
						name: psychAnim.anim,
						prefix: psychAnim.name,
						indices: (psychAnim.indices != null && psychAnim.indices.length > 0) ? psychAnim.indices : null,
						fps: psychAnim.fps,
						loop: psychAnim.loop,
						offsets: {
							x: psychAnim.offsets[0],
							y: psychAnim.offsets[1],
						}
					});
				}

			case VSLICE:
				var inputFmt:VSliceCharacterData = new JsonParser<VSliceCharacterData>().fromJson(content, "character.json");
				output = {
					name: inputFmt.name,

					scale: inputFmt.scale ?? 1,
					flip: inputFmt.flipX ?? false,
					antialiasing: true,
					position: {
						x: inputFmt.offsets[0],
						y: inputFmt.offsets[1],
					},
					cameraOffsets: {
						x: inputFmt.cameraOffsets[0],
						y: inputFmt.cameraOffsets[1],
					},
					animations: [],
					frames: {
						type: (inputFmt.renderType == AnimateAtlas || inputFmt.renderType == MultiAnimateAtlas) ? ANIMATE : SPARROW,
						assets: [inputFmt.assetPath.replace("gameplay/", "")]
					},
					healthIcon: {
						id: inputFmt.healthIcon?.id ?? null,
						scale: inputFmt.healthIcon?.scale ?? null,
						flip: inputFmt.healthIcon?.flipX ?? null
						//offsets: {
						//	x: inputFmt.healthIcon?.offsets[0] ?? null,
						//	y: inputFmt.healthIcon?.offsets[1] ?? null,
						//}
					}
				};

				for (vsliceAnim in inputFmt.animations) {
					output.animations.push({
						name: vsliceAnim.name,
						prefix: vsliceAnim.prefix,
						indices: (vsliceAnim.frameIndices != null && vsliceAnim.frameIndices.length > 0) ? vsliceAnim.frameIndices : null,
						fps: vsliceAnim.frameRate,
						loop: vsliceAnim.looped,
						offsets: {
							x: vsliceAnim.offsets[0],
							y: vsliceAnim.offsets[1],
						}
					});

					if (vsliceAnim.assetPath != null && !output.frames.assets.contains(vsliceAnim.assetPath.replace("gameplay/", "")))
						output.frames.assets.push(vsliceAnim.assetPath.replace("gameplay/", ""));
				}
		}

		File.saveContent(Sys.getCwd() + '/char_output.json', writer.write(output));
	}
}
