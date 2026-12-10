package kernel.system.macros;

import haxe.macro.Printer;
import haxe.macro.Context;
import haxe.macro.Expr;

class RegistryMacro {
	public static function build():Array<Field> {
		var cls = Context.getLocalClass().get();
		var fields = Context.getBuildFields();

		var printer = new Printer();

		// i didnt found a way to directly inject type path using reification...
		inline function makeTypePath(pack:Array<String>, name:String):Expr {
			var parts = pack.concat([name]);
			var expr:Expr = { expr: EConst(CIdent(parts[0])), pos: Context.currentPos() };
			for (i in 1...parts.length)
				expr = { expr: EField(expr, parts[i]), pos: Context.currentPos() };
			return expr;
		}

		inline function debug(msg)
		{
			// Context.info(msg, Context.currentPos());
		}

		if (cls.meta.has(":registryGeneratedAlready") || (cls.superClass != null && cls.superClass.t.get().meta.has(":registryGeneratedAlready")))
			return fields;

		cls.meta.add(":registryGeneratedAlready", [], Context.currentPos());

		Context.info("Generating registry for '" + cls.name + "'...", Context.currentPos());

		var dataFormatPath:TypePath = null;
		var registryClassName:String = "Unknown";
		var registryDataFolder:String = "";

		for (itf in cls.interfaces) {
			if (itf.t.get().name == "IRegistryGen") {
				dataFormatPath = switch (Context.toComplexType(itf.params[0])) {
					case TPath(p): p;
					case _:
						Context.fatalError("Expected type path", Context.currentPos());
						null;
				}
			}
		}

		if (dataFormatPath == null)
			Context.fatalError("No data type for current class.", Context.currentPos());

		debug("Data format for current class its: " + dataFormatPath.name);

		for (meta in cls.meta.get()) {
			if (meta.name == ":registryConstructor") {
				switch (meta.params[0].expr) {
					case EConst(CString(s, kind)):
						registryClassName = s;
					case _:
				}
				switch (meta.params[1].expr) {
					case EConst(CString(s, kind)):
						registryDataFolder = s;
					case _:
				}
			}
		}
		debug("Registry class name for current class its: " + registryClassName);

		var scriptedClass:TypeDefinition = {
			pos: Context.currentPos(),
			pack: cls.pack,
			name: "Scripted" + cls.name,
			kind: TDClass({
				// extends LocalClass
				pack: cls.pack,
				name: cls.name,
				params: []
			}, [
				{
					pack: ["polymod", "hscript"],
					name: "HScriptedClass"
				}
			], false, false, false),
			fields: [],
			meta: [
				{
					name: ":hscriptClass",
					pos: Context.currentPos()
				}
			]
		};

		debug("Scripted class code: \n" + printer.printTypeDefinition(scriptedClass));
		Context.defineType(scriptedClass);

		// this or doing the fucking nested switch
		final baseClassPath:TypePath = {
			pack: cls.pack,
			name: cls.name
		};

		var scriptedClassExpr = makeTypePath(cls.pack, "Scripted" + cls.name);
		var registryClass:TypeDefinition = {
			pos: Context.currentPos(),
			pack: ["kernel", "system", "registry"],
			name: "Registry_" + cls.name,
			kind: TDClass({
				// extends RegistryImpl<LocalClass, DataFmt>
				pack: ["kernel", "system", "registry"],
				name: "RegistryImpl",
				params: [
					// is there an better way to do ts?
					TPType(TPath({pack: cls.pack, name: cls.name, params: []})),
					TPType(TPath(dataFormatPath))
				]
			}, [], false, false, false),
			fields: [
				{
					name: "getClassNames",
					kind: FFun({
						args: [],
						expr: macro {
							return $e{scriptedClassExpr}.listScriptClasses();
						}
					}),
					pos: Context.currentPos(),
					access: [AOverride]
				},
				{
					name: "createScriptedEntry",
					kind: FFun({
						args: [
							{
								name: "clsName",
								type: macro:String
							}
						],
						expr: macro {
							return $e{scriptedClassExpr}.scriptInit(clsName, "Unknown");
						}
					}),
					pos: Context.currentPos(),
					access: [AOverride]
				},
				{
					name: "createEntry",
					kind: FFun({
						args: [
							{
								name: "id",
								type: macro:String
							}
						],
						expr: macro {
							return new $baseClassPath (id);
						}
					}),
					pos: Context.currentPos(),
					access: [AOverride]
				}
			]

		};
		debug("Registry class code: \n" + printer.printTypeDefinition(registryClass));
		Context.defineType(registryClass);

		final registryClassPath:TypePath = {
			pack: registryClass.pack,
			name: registryClass.name
		};

		fields = fields.concat([
			{
				name: "registry",
				kind: FVar(TPath({
					pack: registryClass.pack,
					name: registryClass.name
				})),
				access: [APublic, AStatic],
				pos: Context.currentPos()
			},
			{
				name: "initRegistry",
				kind: FFun({
					args: [],
					expr: macro {
						registry = new $registryClassPath ( $v{registryClassName}, $v{registryDataFolder} );
					}
				}),
				access: [APublic, AStatic],
				pos: Context.currentPos()
			}
		]);
		Context.info("Succefully generated registry for class: " + cls.name, Context.currentPos());

		return fields;
	}
}
