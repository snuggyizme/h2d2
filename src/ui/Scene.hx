package ui;

import haxe.ui.containers.HorizontalSplitter;
import haxe.ui.containers.HBox;
import haxe.ui.containers.VBox;

class Scene extends VBox {
	function new() : Void {
		this.toolBar = new ToolBar();
		this.sourcePanel = new SourcePanel();
		this.viewport = new Viewport();
		this.inspector = new Inspector();
		this.hSplit = new HorizontalSplitter();

		// Mount stuff

		addComponent(toolBar);
		addComponent(hBox);
		hSplit.percentWidth = 100;
		hSplit.percentHeight = 100;
		hSplit.addComponent(sourcePanel);
		hSplit.addComponent(viewport);
		hSplit.addComponent(inspector);
	}

	public var toolBar: ToolBar;
	public var sourcePanel: SourcePanel;
	public var viewport: Viewport;
	public var inspector: Inspector;

	var hBox: HorizontalSplitter;
}