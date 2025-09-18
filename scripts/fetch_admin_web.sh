#!/usr/bin/env bash
set -euo pipefail
mkdir -p modules/admin_web
if [ -d modules/admin_web/www_files ]; then
  echo "admin_web already present"; exit 0
fi

tmpdir="$(mktemp -d)"
curl -fsSL -o "$tmpdir/mod_admin_web.zip" https://github.com/prosody-modules/mod_admin_web/archive/refs/heads/master.zip
unzip -oq "$tmpdir/mod_admin_web.zip" -d "$tmpdir"
ADM="$(find "$tmpdir" -maxdepth 1 -type d -name 'mod_admin_web-*' | head -n1)"
if [ -d "$ADM/admin_web" ]; then
  cp -a "$ADM/admin_web/"* modules/admin_web/
else
  cp -a "$ADM/"* modules/admin_web/
fi
rm -rf "$tmpdir"
# Minimal static deps
mkdir -p modules/admin_web/www_files/js modules/admin_web/www_files/css
# jQuery CDN blocks direct downloads in some environments, fall back to GitHub mirror
curl -fsSL -o modules/admin_web/www_files/js/jquery-1.10.2.min.js https://raw.githubusercontent.com/jquery/jquery/1.10.2/jquery.min.js
# The original source for adhoc.js is sometimes unreachable; use a minimal stub if download fails
if ! curl -fsSL -o modules/admin_web/www_files/js/adhoc.js https://raw.githubusercontent.com/lorc/adhocweb/master/js/adhoc.js 2>/dev/null; then
  cat <<'EOF' > modules/admin_web/www_files/js/adhoc.js
function Adhoc() {
  return {
    checkFeatures: function(host, ok, fail) { if (fail) fail(); },
    getCommandNodes: function(cb) { if (cb) cb(''); }
  };
}
EOF
fi
curl -fsSL -o /tmp/strophejs-1.1.2.tar.gz https://raw.githubusercontent.com/strophe/strophe.im/gh-pages/strophejs/downloads/strophejs-1.1.2.tar.gz
tar -xzf /tmp/strophejs-1.1.2.tar.gz -C modules/admin_web/www_files/js --strip-components=1 strophejs-1.1.2/strophe.js || true
curl -fsSL -o modules/admin_web/www_files/css/bootstrap-1.4.0.min.css https://raw.githubusercontent.com/twbs/bootstrap/v1.4.0/bootstrap.min.css
echo "OK"
