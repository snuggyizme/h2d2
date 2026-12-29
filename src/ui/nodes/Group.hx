package ui.nodes;

import haxe.ui.components.Spacer;
import haxe.ui.containers.HBox;
import haxe.ui.components.Label;
import haxe.ui.containers.VBox;

class Group extends VBox {
	private var label: Label;
	private var hBox: HBox;
	private var spacer: Spacer;
	private var vBox: VBox;


	public function new(name: String, contents: Array<Field>) : Void {
		super();

		addClass("group");
		percentWidth = 95.0; //, Yuh. go wide
		percentHeight = 100.0;

		/*

			TITLE
			HBOX/
				SPACER
				VBOX/
					... content fields ...

		*/

		label = new Label();
		label.text = name;
		addChild(label);

		hBox = new HBox();
		addChild(hBox);

		spacer = new Spacer();
		spacer.width = 4;
		hBox.addChild(spacer);

		vBox = new VBox();
		hBox.addChild(vBox);

		for (field in contents) { vBox.addChild(field); }
	}
}