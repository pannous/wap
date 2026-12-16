# Open decisions

## Should a program's own word shadow a types-module word?
A program that defines a word the types module already has (`suffix operator ³`, `square := it*it`) is refused today ("a function every program has"), so the types module cannot hold words programs commonly define. Options: (a) keep refusing; the types module avoids such words (³ was dropped from numbers.wap for this). (b) A program's own definition shadows the types-module word, with a note. Recommendation: (b): a program's name wins, as a local shadows a global; core cost is still to be measured. Raised by wap-worker on the sqrt2 operator fallout.
