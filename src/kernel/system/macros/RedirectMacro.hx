package kernel.system.macros;

#if macro
import haxe.macro.Printer;
import haxe.macro.Context;
import haxe.macro.Expr;

class RedirectMacro {
	public static function build() {
		var fields = Context.getBuildFields();
		var accumulation:Array<Field> = [];

		for (field in fields) {
			for (meta in field.meta) {
				if (meta.name != ":redirect")
					continue;

				field.kind = FProp("get", "never", switch (field.kind) {
					case FVar(t, e): t;
					case _: null;
				}, null);

				accumulation.push({
					name: 'get_${field.name}',
					kind: FFun({
						args: [],
						expr: macro {
							return $e{meta.params[0]};
						},
						ret: switch (field.kind) {
							case FVar(t, e): t;
							case _: null;
						}
					}),
					access: [APrivate, AInline],
					pos: field.pos
				});
			}
		}

		fields = fields.concat(accumulation);

		return fields;
	}
}
#end
