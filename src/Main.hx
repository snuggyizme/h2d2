import haxe.ui.Toolkit;
import ui.Scene;
import haxe.ui.HaxeUIApp;

class Main extends HaxeUIApp {
	private static function main() : Void {
		new Main();
	}

	public function new() : Void {
		Toolkit.theme = "dark";
		super();
	}

	private override function start() : Void {
		addComponent(scene = new Scene());
		super.start();
	}

	public var scene: Scene;
}