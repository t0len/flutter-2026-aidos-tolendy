#!/usr/bin/env bash
# Layer rules (R10, R19, R41, F13). Prints every violation; empty output = clean.
# Run from the project root:  bash tool/check_layers.sh
cd "$(dirname "$0")/.." || exit 1

# 1. Only core/api and *_repository.dart may import package:http.
grep -rl "package:http" lib/ | grep -vE "^lib/core/api/|_repository\.dart$"

# 2. Only main.dart (the composition root) names an Http… repository.
grep -rlE "Http[A-Za-z]+Repository" lib/ | grep -vE "^lib/main\.dart$|/http_[a-z_]+_repository\.dart$"

# 3. Only core/env.dart reads --dart-define.
grep -rl "fromEnvironment" lib/ | grep -v "^lib/core/env\.dart$"

# 4. No print(), no empty catch.
grep -rnE "(^|[^A-Za-z_])print\(" lib/
grep -rnE "catch \([a-z_]+\) \{\s*\}" lib/

# 5. Screens and notifiers never talk HTTP directly.
grep -rlE "ApiClient" lib/features/*/ui lib/features/*/state 2>/dev/null

exit 0
