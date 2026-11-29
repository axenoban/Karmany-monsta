# Servidor de partidas de Karmany Monsta (M3/M4).
# Construir desde la raíz del repo tras exportar el preset "Linux Server":
#   godot --headless --path . --export-release "Linux Server" build/server/KarmanyServer.x86_64
#   docker build -f deploy/Dockerfile -t karmany-server .
# Variables necesarias en el proveedor (secretas, nunca en el repo):
#   SUPABASE_URL                URL del proyecto Supabase
#   SUPABASE_SERVICE_ROLE_KEY   clave de servicio (solo el servidor la conoce)
# Opcionales: PORT (8910), STATE_DIR (/app/rooms; montar un volumen para
# conservar partidas en curso si el contenedor se reinicia).
# El TLS (wss://) lo pone el proveedor delante del contenedor.
FROM debian:bookworm-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates \
 && rm -rf /var/lib/apt/lists/* \
 && useradd --create-home --uid 10001 karmany \
 && mkdir -p /app/rooms && chown -R karmany /app
COPY --chown=karmany build/server/KarmanyServer.x86_64 /app/KarmanyServer.x86_64
USER karmany
WORKDIR /app
ENV PORT=8910 STATE_DIR=/app/rooms
EXPOSE 8910
# stdbuf: salida línea a línea para que los logs del proveedor se vean al momento.
CMD ["sh", "-c", "exec stdbuf -oL /app/KarmanyServer.x86_64 --headless -- --service --port=${PORT} --state-dir=${STATE_DIR}"]
