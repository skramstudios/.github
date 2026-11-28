#!/usr/bin/env bash
# demo.sh — regenerate the org page's recording (profile/demo.gif) with vhs: the four
# Homebrew tools working together, in a sandbox under /tmp/skramstudios-demo with its own
# config, queue, vault, page, throwaway Synapse and Quick Tunnel, a clean environment.
# It reads nothing from any checkout: only the installed casks and public Docker images.
#
# Usage: scripts/demo.sh   (needs the four casks, vhs, ffmpeg, jq and a running Docker;
#                           the first run pulls images)
set -euo pipefail

cd "$(dirname "$0")/.."
repo=$PWD

missing() { echo "demo.sh: $1 is not installed ($2)" >&2; exit 1; }
for tool in vhs ffmpeg jq docker python3 curl git; do
    command -v "$tool" >/dev/null || missing "$tool" "brew install $tool"
done
prefix=$(brew --prefix 2>/dev/null) || missing brew "https://brew.sh"
for tool in skram skram-vault skram-tunnel skram-chat; do
    [ -x "$prefix/bin/$tool" ] || missing "$tool" "brew install skramstudios/tap/$tool"
done
docker info >/dev/null 2>&1 || { echo "demo.sh: the Docker engine is not answering" >&2; exit 1; }

root=/tmp/skramstudios-demo
home=$root/home
synapse_image=matrixdotorg/synapse:v1.165.0
page_image=nginx:1.27-alpine
synapse_name=skramstudios-demo-synapse
page_name=skramstudios-demo-page
tunnel_project=skramstudios-demo-tunnel
free_port() { python3 -c 'import socket; s = socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1])'; }
synapse_port=$(free_port)
page_port=$(free_port)

# env -i hides the caller's environment; the daemon address rides along, the registry logins do not.
sandbox_env=(env -i HOME="$home" USER=sam TERM=xterm-256color LANG=en_US.UTF-8
    SKRAM_TUNNEL_PROJECT="$tunnel_project" COMPOSE_PROGRESS=quiet
    DOCKER_HOST="$(docker context inspect --format '{{.Endpoints.docker.Host}}')" DOCKER_CONFIG="$root/.docker"
    PATH="$root/bin:/usr/bin:/bin:$prefix/bin")

cleanup() {
    status=$?
    trap - EXIT
    "${sandbox_env[@]}" skram-tunnel stop >/dev/null 2>&1 || true
    "${sandbox_env[@]}" skram kill >/dev/null 2>&1 || true
    docker rm -f "$synapse_name" "$page_name" >/dev/null 2>&1 || true
    # The processor and the tunnel run from $root/bin; nothing of them may outlive the sandbox.
    pkill -f "$root/bin/" 2>/dev/null || true
    sleep 1
    rm -rf "$root" "$repo/.demo-frames"
    exit $status
}
trap cleanup EXIT
docker rm -f "$synapse_name" "$page_name" >/dev/null 2>&1 || true
rm -rf "$root" "$repo/.demo-frames"
mkdir -p "$root/bin" "$root/.docker" "$home/.config/skram" "$home/dev/site/public" "$root/synapse"

# The sandbox HOME hides Docker's compose plugin; point at the real plugin directory only.
plugins=$(dirname "$(readlink -f "$HOME/.docker/cli-plugins/docker-compose" 2>/dev/null || echo "$HOME/.docker/cli-plugins/docker-compose")")
printf '{"cliPluginsExtraDirs":["%s"]}\n' "$plugins" > "$root/.docker/config.json"

for tool in skram skram-vault skram-tunnel skram-chat; do
    cp "$(readlink -f "$prefix/bin/$tool")" "$root/bin/$tool"
done

# Warm every image before vhs starts, so the recording shows no pulls.
for image in "$synapse_image" "$page_image" traefik:v3.4 cloudflare/cloudflared:latest; do
    docker pull -q "$image" >/dev/null
done

# A fixed author for the commits of the sandbox.
printf '[user]\n\tname = sam\n\temail = sam@example.com\n[init]\n\tdefaultBranch = main\n' > "$home/.gitconfig"

# The page, and the deploy that serves it: the same step another agent's job holds the
# lane for, so the recorded deploy waits its turn.
echo '<!doctype html><meta charset=utf-8><title>Review build</title><h1>Review build</h1><p>The new checkout flow, ready for a look.</p>' > "$home/dev/site/public/index.html"
cat > "$home/dev/site/ops.sh" <<EOT
#!/usr/bin/env bash
case "\$1" in
  build)   # build the site
    echo "building the site…"; sleep 14; echo "built" ;;
  deploy)  # serve the review build on a local port
    echo "serving the review build on http://127.0.0.1:$page_port"
    docker rm -f $page_name >/dev/null 2>&1 || true
    docker run -d --name $page_name -p 127.0.0.1:$page_port:80 \\
        -v "\$PWD/public:/usr/share/nginx/html:ro" $page_image >/dev/null
    for _ in \$(seq 30); do curl -fsS http://127.0.0.1:$page_port/ >/dev/null 2>&1 && break; sleep 0.5; done
    echo "up" ;;
  *) echo "usage: ops.sh build|deploy"; exit 1 ;;
esac
EOT
chmod +x "$home/dev/site/ops.sh"
git -C "$home/dev/site" init -q .
git -C "$home/dev/site" remote add origin https://github.com/example/site.git
git -C "$home/dev/site" add -A
git -C "$home/dev/site" commit -qm "review build"

# skram and skram-vault: one config file, one project, one vault with a seeded gotcha.
"${sandbox_env[@]}" bash -c 'cd ~/dev/site && skram init --detect . --yes && skram-vault init ~/vault --namespace site --yes --no-sync' >/dev/null
"${sandbox_env[@]}" skram-vault lore write site tunnels --summary "A Quick Tunnel link changes on every start" --no-sync >/dev/null <<'EOT'
A Quick Tunnel link is new on every start: share it only once the
tunnel is up, and restart to revoke it.
EOT
cat >> "$home/.config/skram/config.yaml" <<EOT
tunnel:
  provider: cloudflared
chat:
  server: http://127.0.0.1:$synapse_port
  account: workstation
  people: [sam]
EOT

# A throwaway Synapse from the public image: no federation, relaxed login limits, listed rooms.
uid=$(id -u) gid=$(id -g)
docker run --rm -e SYNAPSE_SERVER_NAME=localhost -e SYNAPSE_REPORT_STATS=no -e UID="$uid" -e GID="$gid" \
    -v "$root/synapse:/data" "$synapse_image" generate >/dev/null 2>&1
cat > "$root/synapse/extra.yaml" <<'EOT'
federation_domain_whitelist: []
report_stats: false
serve_server_wellknown: false
listeners:
  - port: 8008
    tls: false
    type: http
    bind_addresses: ['::']
    resources:
      - names: [client]
        compress: false
room_list_publication_rules:
  - action: allow
rc_login:
  address: {per_second: 1000, burst_count: 1000}
  account: {per_second: 1000, burst_count: 1000}
  failed_attempts: {per_second: 1000, burst_count: 1000}
EOT
docker run -d --name "$synapse_name" --user "$uid:$gid" -p "127.0.0.1:$synapse_port:8008" \
    -v "$root/synapse:/data" --entrypoint python "$synapse_image" \
    -m synapse.app.homeserver --config-path=/data/homeserver.yaml --config-path=/data/extra.yaml >/dev/null
for _ in $(seq 120); do
    curl -fsS "http://127.0.0.1:$synapse_port/health" >/dev/null 2>&1 && break
    sleep 1
done
curl -fsS "http://127.0.0.1:$synapse_port/health" >/dev/null || { docker logs --tail 30 "$synapse_name" >&2; echo "demo.sh: Synapse did not answer" >&2; exit 1; }

# Two accounts: the machine's (its password goes in on stdin, as the chat README says) and sam's.
for name in workstation sam; do
    docker exec -i "$synapse_name" register_new_matrix_user -c /data/homeserver.yaml \
        -u "$name" --password-file /dev/stdin --no-admin http://localhost:8008 >/dev/null <<< "demo-$name-password"
done
printf 'demo-workstation-password' > "$root/workstation.pw"
"${sandbox_env[@]}" bash -c 'cd ~/dev/site && skram-chat login < '"$root"'/workstation.pw' >/dev/null

# The tape types the page's address, a different port every run.
sed -e "s|@PAGE@|http://127.0.0.1:$page_port|g" -e "s|@ROOT@|$root|g" scripts/demo.tape > "$root/demo.tape"
"${sandbox_env[@]}" vhs -q "$root/demo.tape"

# The tape records each step's exit status in a hidden line; any but 0 fails the regeneration.
for step in build lore deploy tunnel qr note; do
    rc=$(cat "$root/$step.rc" 2>/dev/null || echo missing)
    [ "$rc" = 0 ] || { echo "demo.sh: the recorded '$step' step did not exit 0 (rc: $rc)" >&2; exit 1; }
done

# vhs's own GIF encode fails silently on ffmpeg 9: overlay its text and cursor frames here.
ffmpeg -y -loglevel error -framerate 20 -i .demo-frames/frame-text-%05d.png \
    -framerate 20 -i .demo-frames/frame-cursor-%05d.png \
    -filter_complex "[0][1]overlay,scale=880:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=128[p];[b][p]paletteuse=dither=bayer:bayer_scale=3" \
    profile/demo.gif
ls -la profile/demo.gif
