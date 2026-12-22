# patch.py <in.log.wat> <out.cov.wat> <tag letter>: log_execution prints @cov<tag><id> on stderr, once for each id
import re, sys
PREFIX = f"@cov{sys.argv[3]}"
src = open(sys.argv[1]).read()
log_import = re.search(r' \(import "wasi_snapshot_preview1" "log_execution" \(func \$log_execution \(type (\$\S+)\).*\n', src)
logtype = log_import.group(1)
src = src.replace(log_import.group(0), '')
memory = re.search(r'\(memory (\$\S+)', src)
src = src.replace('\n (export ', '\n (memory $cov 4)\n (export ', 1)
mem = memory.group(1)

fd_write = re.search(r'\(import "wasi_snapshot_preview1" "fd_write" \(func (\$\S+)', src).group(1)
prefix = ''.join(f'  (local.set $at (i32.sub (local.get $at) (i32.const 1)))\n  (i32.store8 {mem} (local.get $at) (i32.const {ord(c)}))\n' for c in reversed(PREFIX))
func = f'''
 (func $log_execution (type {logtype}) (param $id i32)
  (local $base i32) (local $at i32) (local $n i32) (local $k i32)
  (if (i32.load8_u $cov (local.get $id)) (then (return)))
  (i32.store8 $cov (local.get $id) (i32.const 1))
  (local.set $base (i32.sub (i32.mul (memory.size {mem}) (i32.const 65536)) (i32.const 32)))
  (memory.copy $cov {mem} (i32.const 250000) (local.get $base) (i32.const 32))
  ;; digits written backwards from base+27, then a newline at base+28
  (i32.store8 {mem} (i32.add (local.get $base) (i32.const 28)) (i32.const 10))
  (local.set $at (i32.add (local.get $base) (i32.const 28)))
  (local.set $n (local.get $id))
  (loop $digits
   (local.set $at (i32.sub (local.get $at) (i32.const 1)))
   (i32.store8 {mem} (local.get $at) (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10))))
   (local.set $n (i32.div_u (local.get $n) (i32.const 10)))
   (br_if $digits (local.get $n)))
{prefix}  (i32.store {mem} (local.get $base) (local.get $at))
  (i32.store {mem} (i32.add (local.get $base) (i32.const 4)) (i32.sub (i32.add (local.get $base) (i32.const 29)) (local.get $at)))
  (drop (call {fd_write} (i32.const 2) (local.get $base) (i32.const 1) (i32.add (local.get $base) (i32.const 8))))
  (memory.copy {mem} $cov (local.get $base) (i32.const 250000) (i32.const 32))
 )
'''
at = src.rindex("\n)")
src = src[:at] + func + src[at:]
open(sys.argv[2], "w").write(src)
