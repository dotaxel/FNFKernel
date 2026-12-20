package;

class Main {
	public function new() {
		var inputConvert:Int = Util.inputNumber("convertidor? (0 = character, 1 = chart, 2 = stage)", (_) -> _ >= 0 && _ <= 2);

		if (inputConvert == 0)
			new CharConvert();
		else if (inputConvert == 1)
			new ChartConvert();
		else if (inputConvert == 2)
			new StageConvert();
	}

	static function main() {
		new Main();
	}
}
