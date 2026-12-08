#!/bin/sh
SITE=https://alexandre-hamad.fr
NOCACHE=${1:-$(date +%s)}
FAIL=0

for f in index.html en/index.html cv.html en/cv.html a-propos.html en/about.html \
         404.html assets/css/style.css assets/docs/cv.pdf assets/docs/cv-en.pdf; do
  if curl -fsS "$SITE/$f?v=$NOCACHE" -o live.tmp && cmp -s live.tmp "$f"; then
    echo "ok        $f"
  else
    echo "DIFFERENT $f"
    FAIL=1
  fi
done
rm -f live.tmp

expect() {
  got=$(curl -s -o /dev/null -w '%{http_code}' "$SITE$1")
  if [ "$got" = "$2" ]; then
    echo "ok   $1 -> $got"
  else
    echo "FAIL $1 -> $got (attendu $2)"
    FAIL=1
  fi
}
expect /                             200
expect /en/                          200
expect /page-qui-nexiste-pas         404
expect /.ftp-deploy-sync-state.json  404
expect /.github/workflows/deploy.yml 404

exit $FAIL
