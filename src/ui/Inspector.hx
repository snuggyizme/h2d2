package ui;

import haxe.ui.containers.VBox;

class Inspector extends VBox {
	public function new() : Void {
		super();
		
		id = "inspectorPanel";
		addClass("panel");
		backgroundColor = 0x1e1e1e;
		
		percentWidth = 33.0;
		percentHeight = 100.0;
	}
}