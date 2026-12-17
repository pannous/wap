# Open decisions  

## Should a program's own word shadow a types-module word?  
A program that defines a word the types module already has (`suffix operator ³`, `square := it*it`) is refused today ("a function every program has"), so the types module cannot hold words programs commonly define. Options: (a) keep refusing; the types module avoids such words (³ was dropped from numbers.wap for this). (b) A program's own definition shadows the types-module word, with a note. Recommendation: (b): a program's name wins, as a local shadows a global; core cost is still to be measured. Raised by wap-worker on the sqrt2 operator fallout.  

## On a map, does an entry or a word win on dot access?  
`m.count` where m holds a key "count": wiki/map.md:104 and test_maps_wanted:6-7 say the entry wins (5); test_maps_page:12-13 pins the word winning (`entries({count: 5, b: 2})` = 2). keys/values/count are free functions, no map class, so "the map's own class's methods first" has nothing to name. Options: (a) entry wins, map's own words become a map class in types, the pinned line changes; (b) word wins, the wiki sentence and the _wanted line go; (c) parked. Parked (c) 12-17 night; recommendation for the morning: (b), the word wins, since `.count` reading as a word is the familiar convention and `m["count"]` reads the entry.  
