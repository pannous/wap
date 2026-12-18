# The conversion typing chose is the one the emitter emits

Card conversion-chosen, after T5f (notes/coc-t5f.md part 6). Typing chooses how a value gets where a type is wanted
(core/analyze/fits.wap `conversion` and `converted`) and writes most of it into the code: `prim box`, `prim cast`,
the widening row, a word's call. The emitter's `fitted` (emitter.wap, its DEBT) answers "does it fit" a second time,
on wasm layouts, and adds what typing did not write. The goal: typing writes every conversion that does something,
so `fitted` only relabels a reference where typing found the two types one (`Conversion.Same`), and its refusal,
`passes` and `supertype_passes` leave the emitter.

## What fitted still does

| branch | where it fires | what typing writes instead |
|---|---|---|
| given ANYREF, wanted another layout: `cast_called` | a read of a field of a parameter's type, `item: T` laid out as any (values.wap field_declared), read where the holder makes it an int; other reads of an any typing typed as its use | part A: the read is typed any and converted, so `prim cast` is written |
| wanted ANYREF, given a reference | a reference stored where any is held | nothing to do: a reference is an anyref |
| a struct where its supertype is wanted (`supertype_passes`), a list where the list base is (`passes`) | a class's instance where the class it extends is, `list<int>` where `list` is | nothing to do: wasm's subtyping takes it as it is |
| NEVER, two references | code that never finishes; references wasm checks | nothing to do |
| refusal | a value typing let through that no layout takes | a refusal of typing's, where the conversion is chosen |

## The parts

- **A. A field of a parameter's type is read through a cast typing writes.** calls.wap `field_read`: the Get is
  typed any, converted to the type the holder gives the field; inside generic code, where that type is still a
  letter, it stays any. A write to such a field takes the field itself as its place (types.wap `field_held`), so
  the value is boxed, as a field written at the holder's making already is (fits.wap field_checked). The emitter's
  Get no longer casts. core +17.
- **B. fitted relabels only.** Once a measured run shows no `cast_called` from fitted (a probe), `fitted` becomes
  the relabel of a reference, and `passes`, `supertype_passes` and the refusal go; `cast_down` reads the types.
  emit about −15.

## Outcome lines

- Part A: test_type_wanted "a class takes type arguments" (`Pair(1, "a").second`), red today, is the line it aims at.
- Part B: every test as before.
