#!/bin/bash
# Plein ecran sur l'ecran de salle.
#
# Demarre par kiosk.service. cage est un compositeur Wayland a une seule
# fenetre : pas de bureau, pas de gestionnaire d'affichage, pas de session
# graphique complete. Chromium tourne dedans en mode kiosque.
#
# L'adresse de la salle est lue dans /etc/kiosk/url, une seule ligne.
set -euo pipefail

URL_FILE=/etc/kiosk/url
PROFILE=/var/lib/kiosk/profile

if [ ! -r "$URL_FILE" ]; then
  echo "URL absente : ecrire l'adresse de la salle dans $URL_FILE" >&2
  exit 1
fi
URL="$(head -1 "$URL_FILE" | tr -d '[:space:]')"
if [ -z "$URL" ]; then
  echo "$URL_FILE est vide" >&2
  exit 1
fi

# cage a besoin d'un XDG_RUNTIME_DIR qui lui appartienne.
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/kiosk}"
install -d -m 700 "$XDG_RUNTIME_DIR"
install -d -m 700 "$PROFILE"

# Les drapeaux qui comptent, et pourquoi :
#   --use-fake-ui-for-media-stream   accorde micro et camera sans boite de
#       dialogue. Sans lui, le bandeau de permission reste bloque a l'ecran
#       et personne ne peut cliquer dessus : la salle attend indefiniment.
#   --autoplay-policy=...            sinon Chromium refuse de demarrer le flux.
#   --disable-session-crashed-bubble sinon une bulle "Chrome n'a pas ete
#       ferme correctement" masque l'ecran apres une coupure de courant.
#   --noerrdialogs --disable-infobars sinon les bandeaux rognent l'image.
exec cage -- chromium \
  --user-data-dir="$PROFILE" \
  --kiosk \
  --app="$URL" \
  --ozone-platform=wayland \
  --use-fake-ui-for-media-stream \
  --autoplay-policy=no-user-gesture-required \
  --no-first-run \
  --no-default-browser-check \
  --noerrdialogs \
  --disable-infobars \
  --disable-session-crashed-bubble \
  --disable-features=Translate,MediaRouter,GlobalMediaControls \
  --overscroll-history-navigation=0 \
  --disable-pinch
