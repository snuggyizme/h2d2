package ui;

import haxe.ui.containers.menus.MenuBar;

class ToolBar extends MenuBar {
	public function new() {
		super();
		
		id = "toolBar";

		percentWidth = 100.0;
		height = 20;
	}
}