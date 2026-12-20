package;

import InputFormats.VSliceStageData;
import OutputFormats;
import sys.io.File;

using StringTools;

enum abstract StageInputType(Int) from Int {
	public var VSLICE:StageInputType = 0;
}

class StageConvert {
	public function new() {
		var inputConvert:StageInputType = Util.inputNumber("formato? (0 = vslice)", (_) -> _ >= 0 && _ <= 0);
		var content = Util.inputFile("arrastra el archivo");
		var output:KStageData = null;

		var vsliceReader = new json2object.JsonParser<VSliceStageData>();
		var writer = new json2object.JsonWriter<KStageData>(true);

		switch (inputConvert) {
			case VSLICE:
				final vsliceData = vsliceReader.fromJson(content, "stage.json");

				output = {
					name: vsliceData.name,
					props: [],
					characters: [],
					zoom: vsliceData.cameraZoom
				}

				output.characters.push({
					name: "opponent",
					position: {
						x: vsliceData.characters.dad.position[0],
						y: vsliceData.characters.dad.position[1],
						z: 0
					},
					cameraOffsets: {
						x: vsliceData.characters.dad.cameraOffsets[0],
						y: vsliceData.characters.dad.cameraOffsets[1]
					},
					scale: {
						x: vsliceData.characters.dad.scale,
						y: vsliceData.characters.dad.scale,
						z: 1
					},
					rotation: {
						z: vsliceData.characters.dad.angle
					},
					parallax: {
						x: vsliceData.characters.dad.scroll[0],
						y: vsliceData.characters.dad.scroll[1]
					},
					zIndex: vsliceData.characters.dad.zIndex
				});
				output.characters.push({
					name: "player",
					position: {
						x: vsliceData.characters.bf.position[0],
						y: vsliceData.characters.bf.position[1],
						z: 0
					},
					cameraOffsets: {
						x: vsliceData.characters.bf.cameraOffsets[0],
						y: vsliceData.characters.bf.cameraOffsets[1]
					},
					scale: {
						x: vsliceData.characters.bf.scale,
						y: vsliceData.characters.bf.scale,
						z: 1
					},
					rotation: {
						z: vsliceData.characters.bf.angle
					},
					parallax: {
						x: vsliceData.characters.bf.scroll[0],
						y: vsliceData.characters.bf.scroll[1]
					},
					zIndex: vsliceData.characters.bf.zIndex
				});
				output.characters.push({
					name: "extra",
					position: {
						x: vsliceData.characters.gf.position[0],
						y: vsliceData.characters.gf.position[1],
						z: 0
					},
					cameraOffsets: {
						x: vsliceData.characters.gf.cameraOffsets[0],
						y: vsliceData.characters.gf.cameraOffsets[1]
					},
					scale: {
						x: vsliceData.characters.gf.scale,
						y: vsliceData.characters.gf.scale,
						z: 1
					},
					rotation: {
						z: vsliceData.characters.gf.angle
					},
					parallax: {
						x: vsliceData.characters.gf.scroll[0],
						y: vsliceData.characters.gf.scroll[1]
					},
					zIndex: vsliceData.characters.gf.zIndex
				});

				for (prop in vsliceData.props) {
					var scaleX = 1.;
					var scaleY = 1.;

					switch (prop.scale) {
						case Left(v):
							scaleX = scaleY = v;
						case Right(v):
							scaleX = v[0];
							scaleY = v[1];
					}

					var isSolidColor = prop.assetPath.startsWith('#');
					var isAnimated = prop.animations.length > 0;

					var anims:Array<KSpriteAnimationData> = [];

					for (anim in prop.animations) {
						anims.push({
							name: anim.name,
							prefix: anim.prefix,
							indices: (anim.frameIndices != null && anim.frameIndices.length > 0) ? anim.frameIndices : null,
							fps: anim.frameRate,
							loop: anim.looped,
							offsets: {
								x: anim.offsets[0],
								y: anim.offsets[1]
							}
						});
					}

					output.props.push({
						name: prop.name,
						defaultAnimation: prop.startingAnimation,
						animations: anims,
						asset: {
							type: isSolidColor ? SOLID : (isAnimated ? SPARROW : TEXTURE),
							path: isSolidColor ? prop.assetPath : prop.assetPath.replace("gameplay/", "")
						},
						position: {
							x: prop.position[0],
							y: prop.position[1]
						},
						scale: {
							x: scaleX,
							y: scaleY,
							z: 1
						},
						rotation: {
							z: prop.angle
						},
						parallax: {
							x: prop.scroll[0],
							y: prop.scroll[1]
						},
						zIndex: prop.zIndex
					});
				}
		}
		File.saveContent(Sys.getCwd() + '/stage_output.json', writer.write(output));
	}
}
