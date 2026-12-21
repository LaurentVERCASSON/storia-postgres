# Image PostgreSQL de la pile, épinglée par condensat et construite ici plutôt que tirée telle
# quelle : l'image officielle porte des failles HIGH et CRITICAL corrigeables que la veille de
# storia relève (analyse du 28/10/2026), et qu'aucune version publiée ne ferme encore.
FROM postgres:18.7-alpine@sha256:8b91ad9fee480dd9c050dd82285299bd6922db2a7cf19afb00fdb936ec561ce5

# L'image officielle tarde à reprendre les correctifs Alpine : brotli-libs (CVE-2026-111497) le
# 28/10/2026, puis krb5-libs et libxslt (CVE-2026-125350, toutes deux au catalogue KEV) le
# 15/11/2026, que la liste nominative d'alors laissait passer. Tous les paquets sont donc mis à
# jour, à chaque reconstruction hebdomadaire. gosu ne sert qu'à quitter root au démarrage ; compilé avec un
# Go ancien, il porte le reste des failles. Le conteneur démarre directement sous le compte
# postgres (uid 70, propriétaire du volume, vérifié le 28/10/2026) : le script d'entrée n'appelle
# alors plus gosu. Même méthode que les bases d'authentik et d'infisical sur appia.
# Planchers du 03/12/2026 : BusyBox (CVE-2026-140044), OpenSSL (CVE-2026-107494, -124709) et
# libxml2 (CVE-2026-11979, CVE-2026-86138 à -86143).
# Relevés le 19/12/2026 : BusyBox r35 (CVE-2026-124747, CVE-2026-38754) et krb5-libs
# (CVE-2026-137717), corrigeables et encore présents dans l'image publiée le 14/12.
# Ils font échouer la construction si le correctif manque, et empêchent le cache de resservir
# l'ancienne mise à jour des paquets.
RUN apk upgrade --no-cache \
 && apk add --no-cache --upgrade "libxml2>=2.13.9-r5" \
      "busybox>=1.37.0-r35" "busybox-binsh>=1.37.0-r35" "ssl_client>=1.37.0-r35" \
      "krb5-libs>=1.22.4-r0" "libcrypto3>=3.5.10-r0" "libssl3>=3.5.10-r0" \
 && rm /usr/local/bin/gosu
USER postgres
