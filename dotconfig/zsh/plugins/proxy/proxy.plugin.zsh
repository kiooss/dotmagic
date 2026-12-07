function proxy-on() {
  local HOST=${MY_PROXY_HOST:-localhost} PORT=${MY_PROXY_PORT:-7890}
  export https_proxy=http://$HOST:$PORT http_proxy=http://$HOST:$PORT all_proxy=socks5://$HOST:$PORT
  echo "on" > ~/.cache/proxy_state
}

function proxy-off() {
  unset all_proxy https_proxy http_proxy
  echo "off" > ~/.cache/proxy_state
}

function proxy-toggle() {
  if [[ -z "$all_proxy" ]]; then
    proxy-on && echo "proxy on: $all_proxy"
  else
    proxy-off && echo "Proxy off"
  fi
}

function proxy-state() {
  if [[ -z "$all_proxy" ]]; then
    echo -n ""
  else
    echo -n "🚀"
  fi
}

if [[ -f ~/.cache/proxy_state && "$(<~/.cache/proxy_state)" == 'on' ]]; then
  proxy-on
fi

# zle -N proxy-toggle
# Defined shortcut keys:
bindkey -s "\et" '^Uproxy-toggle^M'
