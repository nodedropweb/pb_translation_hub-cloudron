FROM cloudron/base:5.0.0@sha256:04fd70dbd8ad6149c19de39e35718e024417c3e01dc9c6637eaf4a41ec4e596c

ENV PATH=/usr/local/node-22.14.0/bin:$PATH \
    NODE_ENV=production \
    NODE_OPTIONS=--max_old_space_size=1024

RUN mkdir -p /app/code /app/pkg
WORKDIR /app/code

# Oberfläche bauen (SvelteKit, statische Dateien). Die Entwicklungsabhängigkeiten werden danach entfernt.
COPY hub/web_client/package.json hub/web_client/package-lock.json web_client/
RUN cd web_client && NODE_ENV=development npm ci --no-audit --no-fund
COPY hub/web_client web_client/
RUN cd web_client && npm run build && rm -rf node_modules .svelte-kit

# Server
COPY hub/server/package.json hub/server/package-lock.json server/
RUN cd server && npm ci --omit=dev --no-audit --no-fund
COPY hub/server server/

# Das Dateisystem ist schreibgeschützt. Schreiben darf der Hub nur nach /app/data (Addon localstorage):
# Live-Daten und Uploads liegen dort, im Image zeigen Links dorthin.
RUN rm -rf /app/code/server/data /app/code/server/uploads \
 && ln -s /app/data/hub-data /app/code/server/data \
 && ln -s /app/data/uploads /app/code/server/uploads

COPY start.sh config.env.example /app/pkg/
RUN chmod +x /app/pkg/start.sh

CMD [ "/app/pkg/start.sh" ]
