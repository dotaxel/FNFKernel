package kernel.system.registry;

interface IRegistryEntry<T> {
    public var id:String;
    public var data:T;

    public function dispose():Void;
}