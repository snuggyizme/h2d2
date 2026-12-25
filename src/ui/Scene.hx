package ui;

import haxe.ui.containers.HorizontalSplitter;
import haxe.ui.containers.HBox;
import haxe.ui.containers.VBox;

class Scene extends VBox {
	public function new() : Void {
		super();

		percentWidth = 100.0;
		percentHeight = 100.0;

		this.toolBar = new ToolBar();
		this.sourcePanel = new SourcePanel();
		this.viewport = new Viewport(500, 500);
		this.inspector = new Inspector();
		this.hSplit = new HorizontalSplitter();

		// Mount stuff

		addComponent(toolBar);
		addComponent(hSplit);
		hSplit.percentWidth = 100.0;
		hSplit.percentHeight = 100.0;
		hSplit.addComponent(sourcePanel);
		hSplit.addComponent(viewport);
		hSplit.addComponent(inspector);
	}

	public var toolBar: ToolBar;
	public var sourcePanel: SourcePanel;
	public var viewport: Viewport;
	public var inspector: Inspector;

	var hSplit: HorizontalSplitter;
}