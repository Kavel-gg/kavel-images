#!/bin/ash
# Pelican yolk-style entrypoint: run the egg's startup command ($STARTUP, set
# by Wings) in /home/container with {{VAR}} replaced by the variable's value.
cd /home/container || exit 1
postgres --version

INTERNAL_IP=$(ip route get 1 2>/dev/null | awk '{print $(NF-2); exit}')
export INTERNAL_IP

# {{NAME}} -> $NAME. Unlike the yolks (eval echo) nothing else is evaluated
# here; the result runs in ash -c, which expands ${VAR} as before.
s=${STARTUP:-}
out=
while :; do
  case "$s" in *"{{"*"}}"*) ;; *) break ;; esac
  out=$out${s%%"{{"*}
  s=${s#*"{{"}
  name=${s%%"}}"*}
  s=${s#*"}}"}
  case "$name" in
    '' | *[!A-Za-z0-9_]*) out="$out{{$name}}" ;;
    *) eval "out=\$out\${$name-}" ;;
  esac
done
out=$out$s
[ -n "$out" ] || { echo "entrypoint: STARTUP is empty"; exit 1; }

# The template, not the expanded line: variables may hold secrets.
echo ":/home/container\$ ${STARTUP}"
exec /bin/ash -c "$out"
