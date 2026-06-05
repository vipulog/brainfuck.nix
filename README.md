# brainfuck.nix

A pure, dependency-free Brainfuck interpreter written in the Nix expression language. 

It implements a complete Brainfuck execution environment, including tape-pointer manipulation, standard I/O, dynamic tape growth, and loop jump optimization.

## File Structure

- [flake.nix](./flake.nix): The entry point exposing the library.
- [lib.nix](./lib.nix): Defines the top-level API (`lib.parse`).
- [parse.nix](./parse.nix): The core interpreter/evaluation engine.
- [jumptable.nix](./jumptable.nix): Pre-computes jump targets for matching brackets to handle loop jumps.
- [ascii.nix](./ascii.nix): Utility for mapping between characters and their ASCII byte integer representation.

---

## Usage

### 1. Evaluate from the Command Line

You can evaluate Brainfuck programs directly using `nix eval`. 

**Example (Hello World):**
```bash
nix eval github:vipulog/brainfuck.nix#lib.parse --apply 'f: f {
  program = "++++++++[>++++[>++>+++>+++>+<<<<-]>+>+>->>+[<]<-]>>.>---.+++++++..+++.>>.<-.<.+++.------.--------.>>+.>++.";
}'
```
*Output:*
```text
"Hello World!\n"
```

**Example with Input (Echo):**
```bash
nix eval github:vipulog/brainfuck.nix#lib.parse --apply 'f: f {
  program = ",.,.,.";
  input = "Nix";
}'
```
*Output:*
```text
"Nix"
```

### 2. Using as a Flake Input

To use this interpreter in your own Nix projects, add it to your `flake.nix`:

```nix
{
  inputs.brainfuck-nix.url = "github:vipulog/brainfuck.nix";

  outputs = { self, nixpkgs, brainfuck-nix }: {
    # Run a program during evaluation
    myMessage = brainfuck-nix.lib.parse {
      program = "++++++++++[>+++++++>++++++++++>+++>+<<<<-]>++.>+.+++++++..+++.>++.<<+++++++++++++++.>.+++.------.--------.>+.>.";
    };
  };
}
```
