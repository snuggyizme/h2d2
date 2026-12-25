package ui;

import haxe.ui.containers.VBox;

class SourcePanel extends VBox {
	public function new() : Void {
		super();
		
		addClass("panel");
		backgroundColor = 0x1e1e1e;
		
		percentWidth = 25.0;
		percentHeight = 100.0;
	}
}