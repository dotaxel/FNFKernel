package kernel.system.registry;

import polymod.hscript.HScriptedClass;

@:autoBuild(kernel.system.macros.RegistryMacro.build())
interface IRegistryGen<T:Dynamic> extends IRegistryEntry<T> {}
