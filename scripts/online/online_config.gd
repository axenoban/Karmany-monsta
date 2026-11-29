class_name KarmanyOnlineConfig
extends RefCounted

# M3: configuración del juego en línea. La URL de Supabase y su clave pública
# (anon/publishable) están pensadas para ir en el cliente: la seguridad la dan
# las políticas RLS y las funciones SQL. La clave de servicio NUNCA va aquí:
# solo existe como variable de entorno del servidor de partida.
#
# Proyecto Supabase "karmany" (sa-east-1). Clave anon (legacy JWT), pública por diseño. Para pruebas locales se
# pueden sobrescribir en user://online_override.cfg (sección [online]).

const SUPABASE_URL: String = "https://zygilmwrifybfksngrpq.supabase.co"
const SUPABASE_ANON_KEY: String = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp5Z2lsbXdyaWZ5YmZrc25ncnBxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTU5NTE0NzQsImV4cCI6MjExMTUyNzQ3NH0.FkyyY7gVvCmHL6kJheukizs2MbmfwU8HHFWcKL-KTR0"
const OVERRIDE_PATH: String = "user://online_override.cfg"


static func get_values() -> Dictionary:
	var values := {"url": SUPABASE_URL, "key": SUPABASE_ANON_KEY, "rest_prefix": "/rest/v1"}
	var cfg := ConfigFile.new()
	if cfg.load(OVERRIDE_PATH) == OK:
		values.url = String(cfg.get_value("online", "supabase_url", values.url))
		values.key = String(cfg.get_value("online", "supabase_anon_key", values.key))
		values.rest_prefix = String(cfg.get_value("online", "rest_prefix", values.rest_prefix))
	return values


static func is_configured() -> bool:
	var values := get_values()
	return String(values.url).begins_with("http") and not String(values.key).is_empty()
