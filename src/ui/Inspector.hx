package ui;

import haxe.ui.containers.VBox;

class Inspector extends VBox {
	public function new() : Void {
		super();
		
		addClass("panel"); // ts does nothing bruh i have to do ts myself
		backgroundColor = 0x1e1e1e;
		
		percentWidth = 33.0;
		percentHeight = 100.0;
	}
}