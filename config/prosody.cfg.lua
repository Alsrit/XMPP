admins = { "admin@cg-formula.ru" }

plugin_paths = { "/usr/lib/prosody/modules", "/usr/local/lib/prosody/modules" }

modules_enabled = {
  "bosh";
  "websocket";
  "turncredentials";
  "admin_web";
}

turncredentials_secret = "changeme"
turncredentials_host = "turn.cg-formula.ru"
turncredentials_port = 3478

c2s_require_encryption = false

http_ports = { 5280 }

VirtualHost "cg-formula.ru"
