package ui;

import haxe.ui.containers.HorizontalSplitter;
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
		this.leftSplit = new HorizontalSplitter();
		this.rightSplit = new HorizontalSplitter();

		// Mount stuff

		addComponent(toolBar);
		addComponent(leftSplit);
		leftSplit.percentWidth = 100.0;
		leftSplit.percentHeight = 100.0;
		leftSplit.addComponent(sourcePanel);
		leftSplit.addComponent(rightSplit);
		rightSplit.percentWidth = 75.0;
		rightSplit.percentHeight = 100.0;
		rightSplit.addComponent(viewport);
		rightSplit.addComponent(inspector);
	}

	public var toolBar: ToolBar;
	public var sourcePanel: SourcePanel;
	public var viewport: Viewport;
	public var inspector: Inspector;

	var leftSplit: HorizontalSplitter;
	var rightSplit: HorizontalSplitter;
}