#!/usr/bin/env bash
# Boots the real PHP API on a throwaway SQLite database and checks the request form, the visit counter and the staff pages' routes.
# Run from the project folder: bash test/php-api.sh   (needs php with pdo_sqlite)
set -u
T=$(mktemp -d); trap 'kill $PID 2>/dev/null; rm -rf "$T"' EXIT
cat > "$T/cfg.php" <<PHP
<?php return ['driver' => 'sqlite', 'sqlite_path' => '$T/t.db', 'site_url' => 'http://localhost:8099', 'site_name' => 'Test', 'allowed_hosts' => ['localhost']];
PHP
DVD_CONFIG="$T/cfg.php" php -r '
require "server/api/lib.php"; $pdo = dvd_db(); dvd_create_tables($pdo, "sqlite");
$pdo->prepare("INSERT INTO dvd_admins (email, password_hash, created_at) VALUES (?,?,?)")->execute(["boss@example.com", password_hash("a-long-test-password", PASSWORD_DEFAULT), dvd_now()]);'
# Pretend this site was installed before requests and visits existed: they must be created on first use.
DVD_CONFIG="$T/cfg.php" php -r 'require "server/api/lib.php"; $d = dvd_db(); $d->exec("DROP TABLE dvd_requests"); $d->exec("DROP TABLE dvd_hits");'
cat > "$T/router.php" <<'PHP'
<?php
if (preg_match('#^/api/v1/(.*)$#', parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH), $m)) { $_GET['route'] = $m[1]; require getcwd() . '/server/api/index.php'; return true; }
return false;
PHP
DVD_CONFIG="$T/cfg.php" php -S localhost:8099 "$T/router.php" >/dev/null 2>&1 & PID=$!
sleep 1
B=http://localhost:8099/api/v1; FAIL=0
ok() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1 (got '$2', wanted '$3')"; FAIL=1; fi; }
J='-H Content-Type:application/json'
code() { curl -s -o /dev/null -w '%{http_code}' "$@"; }
GOOD='{"kind":"invest","full_name":"Ada Obi","phone":"0803 000 0000","email":"Ada@Example.com","consent":true,"interest":"Investing"}'
ok "waitlist form saves"            "$(code -X POST $J -d "$GOOD" $B/requests)" 201
ok "no consent is refused"          "$(code -X POST $J -d '{"kind":"invest","full_name":"Ada Obi","phone":"08030000000","email":"a@b.co"}' $B/requests)" 422
ok "bad email is refused"           "$(code -X POST $J -d '{"kind":"check","full_name":"Ada Obi","phone":"08030000000","email":"a@b, c@d.co","consent":true}' $B/requests)" 422
ok "bad phone is refused"           "$(code -X POST $J -d '{"kind":"check","full_name":"Ada Obi","phone":"123","email":"a@b.co","consent":true}' $B/requests)" 422
ok "honeypot looks saved, is not"   "$(code -X POST $J -d '{"website":"spam","kind":"check","full_name":"Bot Bot","phone":"08030000000","email":"a@b.co","consent":true}' $B/requests)" 201
ok "other site's origin refused"    "$(code -X POST $J -H 'Origin: https://evil.example' -d "$GOOD" $B/requests)" 403
for i in 1 2 3 4; do code -X POST $J -d "$GOOD" $B/requests >/dev/null; done
ok "sixth request in an hour: 429"  "$(code -X POST $J -d "$GOOD" $B/requests)" 429
ok "page view counts"               "$(code -X POST $J -d '{"path":"/pricing?x=1"}' $B/hit)" 200
curl -s -X POST $J -d '{"path":"/pricing"}' $B/hit >/dev/null
curl -s -X POST $J -d '{"path":"/admin/articles"}' $B/hit >/dev/null
curl -s -X POST $J -d '{"path":"/<script>"}' $B/hit >/dev/null
ok "admin list needs sign-in"       "$(code $B/admin/requests)" 401
ok "admin stats need sign-in"       "$(code $B/admin/stats)" 401
CJ="$T/jar"
CSRF=$(curl -s -c "$CJ" -X POST $J -d '{"email":"boss@example.com","password":"a-long-test-password"}' $B/admin/login | php -r '$j=json_decode(stream_get_contents(STDIN),true); echo $j["data"]["csrf"] ?? "";')
ok "staff sign-in gives a token"    "$([ -n "$CSRF" ] && echo yes || echo no)" yes
LIST=$(curl -s -b "$CJ" $B/admin/requests)
ok "list has 5 saved requests"      "$(echo "$LIST" | php -r '$j=json_decode(stream_get_contents(STDIN),true); echo count($j["data"]);')" 5
ok "email is lower-cased"           "$(echo "$LIST" | php -r '$j=json_decode(stream_get_contents(STDIN),true); echo $j["data"][0]["email"];')" ada@example.com
ID=$(echo "$LIST" | php -r '$j=json_decode(stream_get_contents(STDIN),true); echo $j["data"][0]["id"];')
ok "mark handled"                   "$(code -b "$CJ" -X POST $J -H "X-CSRF-Token: $CSRF" -d '{"handled":true}' $B/admin/requests/$ID/handled)" 200
ok "handled sticks"                 "$(curl -s -b "$CJ" $B/admin/requests | php -r '$j=json_decode(stream_get_contents(STDIN),true); echo $j["data"][0]["handled"] ? "yes":"no";')" yes
STATS=$(curl -s -b "$CJ" $B/admin/stats)
ok "30 days listed"                 "$(echo "$STATS" | php -r '$j=json_decode(stream_get_contents(STDIN),true); echo count($j["data"]["days"]);')" 30
ok "/pricing counted twice"         "$(echo "$STATS" | php -r '$j=json_decode(stream_get_contents(STDIN),true); foreach($j["data"]["top"] as $x) if($x["path"]==="/pricing") echo $x["n"];')" 2
ok "admin and junk paths not counted" "$(echo "$STATS" | php -r '$j=json_decode(stream_get_contents(STDIN),true); echo count($j["data"]["top"]);')" 1
ok "articles still list"            "$(code $B/articles)" 200
exit $FAIL
