import haxe.ui.Toolkit;
import ui.Scene;
import haxe.ui.HaxeUIApp;

class Main extends HaxeUIApp {
	private static function main() : Void {
		new Main();
	}

	public function new() : Void {
		Toolkit.theme = "dark";
		Toolkit.styleSheet.parse(Assets.getText("assets/styles.css"));
		super();
	}

	public override function start() : Void {
		addComponent(scene = new Scene());
		super.start();
	}

	public var scene: Scene;
}