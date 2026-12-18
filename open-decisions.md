# Open decisions  

## Red-test sprint (wap-sprint-a)  
- test_theory_elaborate_wanted "a pattern inside a pattern is refused" vs test_theory_elaborate "a pattern inside a  
  pattern computes" / "falls to the next arm": they contradict. Recommend: keep the computing lines, drop the wanted one.  
- test_effects "a function changing a list it made itself stays pure" expects Allocation; L65 expects Pure for a  
  function writing `[]`. Recommend: both Pure (a list made and changed inside is no outside effect), name kept.  
- A block given to a function assigning a main-level variable: block.md and signal.md write it without `global`,  
  charged.md §3 says `global` is needed (14 red lines). Recommend: no `global` needed (block.md); charged.md follows.  
- ≈60 red tests that look wrong (retired words, non-canonical expected spellings, names colliding with words, unpinned  
  forms), grouped with a recommendation each: data/sprint/wrong-tests.md on branch reds-sprint.  
