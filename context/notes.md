# Author Notes

The following are notes that need to be turned into tasks or the Author wants to keep track of.
Do not read or act on them unless directed to do so explicitely.


## Notes

  * BUG
    - the factorials do not match
      
      ❯ ./build/target/tcofactorial 2
      -2102132736
      ❯ ./build/target/factorial 2
      2      
      ❯

* add tasks for 
* Ptr 'T
  * add to ownership tracker
    * simple addition or lots of work?
* Generic Structs?

* remap roadmap
  * refactor big semantic phases into sub packages
    * and split into separate files
  * modules
    * inner modules
    * multifile!
  * by name
  * arrays
  * SimpSeq?





* zed 
  * does not appear to color function values well
    * can't repro
  * `where` is not colored

* On struct ownership:
  * change to non move by default
    * have them work like lambdas
    * if they borrow and don't escape their scope, that's legal.
    * this allows for non escaping structs within functions
  * Introduce move constructors (call site?)
    * just like move lambdas
      * struct Person { name }
      * let p = ~Person { fede } // can escape


* LSP is broken, paps are displayed as $environment something
* LSP still has problems with coloring


* NEEDS A TASK: 
  * split ownership analyzer into files within a subpackage.
  * organize the samples in subfolders
    * remove crap, work interactively.

* feedback for the ir for a couple programs
  * https://claude.ai/share/b42440d0-9f9c-41a0-a9cd-065e12d0d0f4

## Abridged hand-wavy roadmap


* Protocols (required for the new mem stuff and also I have operators for int and float ( +, +.) that are a pain)
* Intrinsic arrays, make [] work, arrays are an intrinsic type like structs and they can have a type parameter    
  but are not really HM polymoprhic - I have monomorphic arrays and functions and I want that to go away.
  * Get: let x1 = xs[1];
  * Set: xs[2] = 1;
* Enums (but not yet unions)
* modules (nested module, single compilation unit)
* multiple compilation units (as of today I can only compile a single file), each one is a module
  * abridged version, include mode. not parallel or concurrent.
* with multiple compilation units I can make the prelude a file itself instead of a bunch or programatically injected ast nodes that uses ffi to call the c libcmml (a bunch of c functions I link against).
  * and we can reimplement most of the c runtime in mml, afaiu.
* SimpSeq
...
