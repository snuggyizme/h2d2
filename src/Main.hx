import h2sl.H2slUtils;
import openfl.Assets;
import haxe.ui.Toolkit;
import ui.Scene;
import haxe.ui.HaxeUIApp;

class Main extends HaxeUIApp {
	private static function main() : Void {
		var app = new Main();
		app.ready(
			function() : Void {
				app.addComponent(app.scene = new Scene());
				app.start();
			}
		);
	}

	public function new() : Void {
		super();

		Toolkit.theme = "dark";
		Toolkit.styleSheet.parse(Assets.getText("assets/styles.css"));

		// Lexer testing
		var sample: String = Assets.getText("h2slSamples/1.h2sl");
		H2slUtils.transpileToGLSL(sample);
	}

	public var scene: Scene;
}
