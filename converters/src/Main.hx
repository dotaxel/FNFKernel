package;

class Main {
	public function new() {
		var inputConvert:Int = Util.inputNumber("convertidor? (0 = character, 1 = chart)", (_) -> _ >= 0 && _ <= 1);

		if (inputConvert == 0)
			new CharConvert();
		else if (inputConvert == 1)
			new ChartConvert();
	}

	static function main() {
		new Main();
	}
}
