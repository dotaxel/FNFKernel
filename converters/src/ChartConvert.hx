package;

import moonchart.formats.fnf.FNFVSlice;
import haxe.Json;
import sys.io.File;
import InputFormats;
import OutputFormats;

using StringTools;

enum abstract ChartInputType(Int) from Int {
	public var PSYCH:ChartInputType = 0;
	public var VSLICE:ChartInputType = 1;
}

class ChartConvert {
	final EASE_TYPE_DIR_REGEX:EReg = ~/(In|Out|InOut)$/i;

	public function new() {
		var inputConvert:ChartInputType = Util.inputNumber("formato? (0 = psych, 1 = vslice)", (_) -> _ >= 0 && _ <= 1);
		var content = Util.inputFile("arrastra el chart");
		var meta = Util.inputFile("arrastra el meta");

		var output:KChartData = null;

		switch (inputConvert) {
			case PSYCH:

			case VSLICE:
				var vslice = new FNFVSlice().fromJson(content, meta);
				var strumLines:Array<KStrumLine> = [];

				var characters = [
					vslice.meta.playData.characters.opponent,
					vslice.meta.playData.characters.player,
					vslice.meta.playData.characters.girlfriend
				];
				for (i => plr in characters) {
					strumLines.push({
						role: i == 0 ? OPPONENT : (i == 1 ? PLAYER : EXTRA),
						singers: [plr],
						visible: i != 2,
						// girlfriend ni se va a ver alaverga
						pivot: 0.25 + (0.5) * i,
						spacing: 1,
						notes: []
					});
				}

				var notes = vslice.getNotes('hard');

				for (note in notes) {
					var pyr = Math.floor(note.lane / 4);
					var lane = note.lane % 4;

					strumLines[pyr].notes.push({
						time: note.time * 0.001,
						lane: lane,
						length: note.length * 0.001
					});
				}

				var evs:Array<KChartEvent> = [];

				for (ev in vslice.getEvents()) {
					switch (ev.name) {
						case "ZoomCamera":
							final zoom:Float = ev.data?.zoom ?? 1;
							final duration:Float = ev.data?.duration ?? 4;
							final mode:String = ev.data?.mode ?? "direct";
							var ease = ev.data?.ease ?? "linear";
							var easeDir = ev.data?.easeDir ?? "in";

							if (EASE_TYPE_DIR_REGEX.match(ease) || ease == 'linear')
								easeDir = '';

							if (ease == "INSTANT") {
								evs.push({
									event: "ZoomCamera",
									time: ev.time * 0.001,
									data: {
										zoom: zoom,
										kind: "instant",
										stageRelative: mode == "stage"
									}
								});
							} else {
								evs.push({
									event: "ZoomCamera",
									time: ev.time * 0.001,
									data: {
										zoom: zoom,
										kind: "tween",
										stageRelative: mode == "stage",
										easing: ease + easeDir,
										duration: duration
									}
								});
							}

						case "FocusCamera":
							final charId = ev.data?.char ?? ev.data ?? -1;

							final char:String = switch (charId) {
								// bf
								case 0: characters[1];
								// dad
								case 1: characters[0];
								// gf
								case 2: characters[2];
								case _: "";
							}
							final x:Float = ev.data?.x ?? 0;
							final y:Float = ev.data?.y ?? 0;
							final ease = ev.data?.ease ?? "CLASSIC";
							final easeDir = ev.data?.easeDir ?? "in";
							final dur:Float = ev.data?.duration ?? 0;

							if (ease == "CLASSIC") {
								evs.push({
									event: "FocusCamera",
									time: ev.time * 0.001,
									data: {
										character: char,
										kind: "focus",
										x: x,
										y: y,
										z: 0
									}
								});
							} else if (ease == "INSTANT") {
								evs.push({
									event: "FocusCamera",
									time: ev.time * 0.001,
									data: {
										character: char,
										kind: "instant",
										x: x,
										y: y,
										z: 0
									}
								});
							} else {
								evs.push({
									event: "FocusCamera",
									time: ev.time * 0.001,
									data: {
										character: char,
										kind: "tween",
										easing: ease + easeDir,
										duration: dur,
										x: x,
										y: y,
										z: 0
									}
								});
							}
					}
				}

				output = {
					characters: characters,
					strumlines: strumLines,
					stage: vslice.meta.playData.stage,
					displayName: vslice.meta.songName,
					bpm: vslice.meta.timeChanges[0].bpm,
					speed: vslice.data.scrollSpeed.get('hard'),
					events: evs,
					vocals: SPLIT_BY_SINGER
				};
		}

		File.saveContent(Sys.getCwd() + '/chart_output.json', Json.stringify(output));
	}
}
