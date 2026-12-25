package ui;

import openfl.display.Sprite;
import openfl.display.PNGEncoderOptions;
import haxe.io.Bytes;
import openfl.filters.ShaderFilter;
import openfl.display.Shader;
import openfl.display.Bitmap;
import openfl.display.BitmapData;
import haxe.ui.core.Component;

class Viewport extends Component {
	public static inline final HAXE_COLOUR: Int = 0xEA8220;

	public function new(renderW: Int, renderH: Int) : Void {
		super();

		id = "canvasPane";
		percentWidth = 67.0;
		percentHeight = 100.0;

		renderBuffer = new BitmapData(renderW, renderH, true, HAXE_COLOUR);
		
		renderCanvas = new Sprite();

		screenDisplay = new Bitmap(renderBuffer);
		screenDisplay.smoothing = true;
		addChild(screenDisplay);
	}

	public var renderBuffer: BitmapData;
	public var renderCanvas: Sprite;

	private var screenDisplay: Bitmap;

	public function setShader(shader: Shader) : Void {
		renderCanvas.filters = [new ShaderFilter(shader)];
	}

	public function renderFrame() : Void {
		renderBuffer.fillRect(renderBuffer.rect, HAXE_COLOUR);
	}

	private override function validateComponentLayout() : Bool {
		var b: Bool = super.validateComponentLayout();
		if ( ( screenDisplay != null ) && ( width > 0 ) && ( height > 0 ) ) {
			var scale = Math.min(width / renderBuffer.width, height / renderBuffer.height);
			screenDisplay.scaleX = scale;
			screenDisplay.scaleY = scale;
			screenDisplay.x = (width - screenDisplay.width) * 0.5;
			screenDisplay.y = (height - screenDisplay.height) * 0.5;
		}
		return b;
	}

	public function exportPNG() : Bytes {
		renderFrame();
		return renderBuffer.encode(renderBuffer.rect, new PNGEncoderOptions());
	}
}