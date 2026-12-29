enter @snuggyizme 28/12/26\
{

I'll ramble here as long as I'm alone, but surely it'll be a good read lol
Meant as like a general chat if I find friends :P
Nah I'll talk about the idea here tho to clarify stuff.

The main mission of H2D2 is to save peoples' (and, really just my) time when they write shaders (mostly shader ART, but I guess this *could* be useful for like, shaders for video games). H2D2 itself is pretty uninteresting IMO so like, summary! H2D2 is an app with a code editor and an inspector for changing uniforms, a viewport for viewing your shader, and with controls for exporting images/videos(ffmpeg)[*1].
It orange.

AAANNYWAYYYS,,,,,,,,, h2sl...

H2SL just wants to be funner and easier to make shader art and wants to make iterating fast.
The H2SL plan:\
- BUFFER FRAME LOOPS:\
	~~I have nothing better to call them lol.~~

	You can define a loop that will automatically budget the amount of iterations it runs per frame, storing its data in two alternating buffers that swap before it runs again.

	Because this system is the major thing in H2SL, the compiled GLSL source will be pretty heavily influenced by it. Because the way we have to do it to manage having an infinite amount of loops (talking about seperate loops, not infinite iterations (we can have that too tho)) is seperating the compiled code into sections:
	```glsl
	/*
		I admittedly don't fully know what all the transpiled code
		will look like. Pieces of code in comments
		just means 'roughly do this' :3
		kthxbye
	*/

	/*
		(H2SL SOURCE):

		buffer vec2 foo = vec2(50.0, 9.0);

		define pass over 60_000_000 {
			$foo += vec2(1.9 * ITERATION);
		}

		vec2 foo = fract($foo);
		return vec4(foo.x, foo.y, foo.y, 1.0);
	*/

	// (THEORETICAL COMPILED GLSL):

	// uniform sampler2D ping;
	// uniform sampler2D pong;
	uniform int _h2_section = 0;
	uniform int _h2_i = 0;

	out vec4 fragColor;

	void main() {
		switch (_h2_section) {
			case -1:
				// ...set up initial buffer...
				break;
			case 0:
				// ...for loop over calculated iterations... 
					// foo += vec2(1.9 * _h2_i);
				break;
			case 1:
				fragColor = vec4(foo.x, foo.y, foo.y, 1.0);
				break;
		}
	}
	```
	Every time we draw a frame we switch our section and get to the right place. If it's a loop we do some math to find out how many iterations we can pull off in a frame to hit a ms execution target, or hit a min/max.

	Syntax of the loops:
	They have to be defined in a way that is easy for the user to understand that it:
	1. Iterates
	2. Doesn't have access to the scope above it
	3. Relates to frames / repeated action
	
	I'm not entirely set on this, but I don't mind it so it's the canon right now:
	```glsl
	/* H2SL SRC

	; Iterate over an amount with 'over'
	define pass over 60_000 {}

	; Iterate infinitely until break
	define pass {}

	; Doesn't have to be a block:
	define pass over 600 $x++;

	*/
	```

	It'd be perfect if it weren't so long-
	
	It perfectly describs it as being seperated from the scope (define) and being repeated action (pass) and iterating (over is similar to 'for', I guess)
- NUMERAL SUFFIXES:\
	A way simpler one. You can write any letters (any maybe underscores but I like, forgot) to the right of a float/int literal and the compiler won't care. Can be handy. Ik I'll use them personally, as I used to write types/units in comments in my godot project @exports:
	```glsl
	/* H2SL SRC

	float guh = 3.0googoo;
	float speed = 90metresPerSecond;
	float speedBurgers = 201.324mph;
	float pleccativeValue = 90plec;
	vec3 pleccativeNumber = vec3(
		0.0positive,
		1.0negative,
		6.9pleccative,
	)

	*/
	```
- VISIBILITY:\
	I'm surprised I haven't heard about anyone doing this.
	Update, I googled it- everyon'es doing it. FUCkkk ok anyway. Should be pretty straight forward, blah blah, they default to private, except I changed how functions look:

	```glsl
	/* H2SL SRC
	
	func name(int arg) -> bool { ; Private
		; The do nothing machine:
		arg = arg;
		arg = arg;
		; Idk dude I'm tired
		return FALSE;
	}

	private func name() -> void {}

	public func name() -> void {}

	int i; Private	

	*/
	```
	Cry about it, I like func, it's fun key. and yeah pub/priv doesn't look satisfying in front a type name, and it makes it easier to parse, soooooooooo yuh


	exit stage riiigghhhtttt----

}\
exit @snuggyizme 28/12/26

enter @snuggyizme 29/12/26\
{
	
When vec3/vec4 uniforms can be eventually set with some sort of compiler flag to be viewable as a colour instead of a raw vec4, ui.nodes.Property can just be expanded to have something like this:
```rust
COLOUR(vector: Property /* vec3/vec4 */);
```

}\
exit @snuggyizme 29/12/26

*1 Reminder to add controls for FPS, render time in seconds or frames (2 fields that setter eachother) :3