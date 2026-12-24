# Cloud landing suite: land-cloud-approved-landed

## Setup warnings
none

- Branch: land-cloud-approved-landed @ 820ce7823 "test: the approved branches on the batch"; first parent 76e8983f2; main 0e339ddf4
- (Note: the push that fired this run was land-cloud-as-marks-type-4 f933d534; it already had a claim/results, so the newest unclaimed branch was run.)
- Areas asked: certificates check class_init class_page class_wanted conditions_forms dsl_page dynamic effects errors errors_wanted events functions functions_library functions_page functions_wanted guardrails hello keyword_wanted lambda_page lambda_wanted law_runs laws_page lean_export lists lists_wanted matching_wanted optional_page optional_wanted proof_page records reflection_page rules samples self signal_wanted signals signature_wanted theory theory_connectives theory_elaborate theory_logic theory_statements theory_subtypes theory_verify type_page types types_own 
- Areas run: all 48 asked (81 test files, each with ✓/✗ lines). NOT RUN: none. Samples folder cloned and run.
- Baseline: 0deb4518c, 89 minutes old: 5397 ✓, 639 ✗, 10 ⊘ in 472 tests (whole suite)
- This run: 1766 ✓, 180 ✗, 1 ⊘ in 81 tests, 3836 s (about 64 min; test_samples.sh alone took ~40 min)
- Native wap built: yes (hello green, 11 ✓). Compiler packed: yes (wap1-ed6fa5d4de2f98ea, 5.4M, /tmp/build.tar.xz)
- Setup: 16 s toolchain

## NEWLY FAILING (2, both wap/test_samples.sh; run.txt lists them as regressions not in test/reds.txt)
✗ every headless sample compiles: got /home/user/wap/samples/crates/regex_and_sha2.wap line 1:1: no module crate: neither crate.wap nor crate.warp beside the program or in /home/user/wap/data/wap-tests/wap1-ed6fa5d4de2f98ea/bin/wap-seed/lib and its folders: #!/usr/bin/env warp
✗ every sample with a kept text prints it: got acceleration/gpu_f16.wap: <  --- 

Likely environmental on Linux: missing modules crate, js, cargo (samples/crates, modules), python numpy sample (tolist), and kept-text mismatches (e.g. acceleration/gpu_f16.wap). Not triaged further.

## NEW lines (test file not in baseline)
none found by name comparison

## NEWLY PASSING: 47 (names red in baseline, green here; first 20)
3 is an int
Q.methods
`other` stands for the cases left out
a bottom of zero is refused
a bound no hypothesis gives is not Proved
a call no declaration fits names why each does not, a refusal inside an argument included
a call no declaration of its operator fits is refused
a choice by a proposition nothing decides is refused
a definition's levels are found where it is used
a function value it is given is called with effects nothing knows: no Pure is claimed past it
a host's operation giving a type that may be a proposition proves nothing
a law of a function calling a function value it is given is run, never proved from the list as it was given
a law of a function whose callee grows its list is run, never proved from the list as it was given
a list whose type says it holds an item has a position in range
a match has one arm for the cases left out
a match's patterns are cases
a parameter of a family over a computed index reads its index with the program's functions
a part of a value is never given a value as if it were a name
a pattern names each field once
a phrase head of a type name matches an enum's cases

run.txt also reports as fixed-green: test_keyword_wanted.wap Q.methods; test_theory_arithmetic a list whose type says it holds an item has a position in range; test_theory_verify_wanted a parameter of a family over a computed index.
