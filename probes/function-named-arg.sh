# a named function handed where a () -> bool parameter is asked
source "$(dirname "$0")/../test/wap/compile.sh"
check "a named function is a () -> bool argument" "$(ran named_function 'over(): bool := yes
twice(done: () -> bool, n: int): bool := done()
twice(over, 2)')" "yes"
