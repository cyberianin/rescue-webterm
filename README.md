# Rescue Web Terminal

The Docker image uses Ubuntu **22.04** and `ttyd` **1.7.7** (`Dockerfile`). The `cloudflared` Compose service uses the unpinned `latest` tag.

Maintainer: [cyberianin](https://github.com/cyberianin).

Repository:

```bash
git@github.com:cyberianin/rescue-webterm.git
```

Rescue Web Terminal is a Docker-based browser terminal for emergency server access and maintenance.

The project starts a web terminal using `ttyd` and provides shell access through a browser. It can be useful when SSH access is unavailable, inconvenient, or when a temporary browser-based terminal is needed.

## What it does

This project runs a web terminal in Docker and exposes it through a browser.

It can be used for:

* Server recovery
* Emergency maintenance
* Checking logs
* Managing Docker containers
* Inspecting network settings
* Editing configuration files
* Running interactive terminal programs such as `nano`, `vim`, `top`, and `htop`

The terminal runs through `nsenter`, which allows the container to enter the host system namespaces.

## Important notice

This project is intended for temporary administrative access.

The container is highly privileged and can access the host system. Anyone who gets access to the web terminal may be able to control the server.

Use a strong password and stop the container when it is no longer needed.

Do not commit your real `.env` file to GitHub.

## Project structure

```text
rescue-webterm/
├── Dockerfile
├── entrypoint.sh
├── compose.yaml
├── .env.example
├── .gitignore
└── README.md
```

## Requirements

The server must have:

* Docker
* Docker Compose plugin
* Internet access for building the image
* Access to the repository

Check Docker:

```bash
docker --version
```

Check Docker Compose:

```bash
docker compose version
```

## Installation

Clone the repository:

```bash
git clone git@github.com:cyberianin/rescue-webterm.git
cd rescue-webterm
```

Or clone with HTTPS:

```bash
git clone https://github.com/cyberianin/rescue-webterm.git
cd rescue-webterm
```

## Configuration

Create the `.env` file from the example:

```bash
cp .env.example .env
```

Edit `.env`:

```bash
nano .env
```

Example:

```env
TTYD_USER=admin
TTYD_PASSWORD=CHANGE_ME_TO_LONG_RANDOM_PASSWORD
TTYD_PORT=7681
TTYD_MAX_CLIENTS=2
```

## Environment variables

### `TTYD_USER`

Username for the web terminal login.

Example:

```env
TTYD_USER=admin
```

### `TTYD_PASSWORD`

Password for the web terminal login.

Use a long random password.

Example:

```env
TTYD_PASSWORD=very_long_random_password_here
```

### `TTYD_PORT`

Port used by the web terminal.

Default:

```env
TTYD_PORT=7681
```

If the port is changed, the terminal will be available on the new port.

Example:

```env
TTYD_PORT=8765
```

### `TTYD_MAX_CLIENTS`

Maximum number of simultaneous web terminal connections.

Example:

```env
TTYD_MAX_CLIENTS=2
```

## Start

Build and start the containers:

```bash
docker compose up -d --build
```

Check running containers:

```bash
docker ps
```

Check logs:

```bash
docker compose logs -f
```

## Open the terminal

Open in browser:

```text
http://SERVER_IP:7681
```

Replace `SERVER_IP` with the server IP address.

If another port is configured in `.env`, use that port instead.

Example:

```text
http://SERVER_IP:8765
```

Then log in using:

```text
Username: value from TTYD_USER
Password: value from TTYD_PASSWORD
```

## Cloudflare Quick Tunnel

If direct access by IP and port is not available, the project can use Cloudflare Quick Tunnel.

Check tunnel logs:

```bash
docker logs rescue_webterm_tunnel --tail=100
```

Look for a generated URL like:

```text
https://example-random-name.trycloudflare.com
```

Open that URL in a browser and log in with the username and password from `.env`.

## Common commands

Check system information:

```bash
hostname
whoami
uname -a
cat /etc/os-release
```

Check disk usage:

```bash
df -h
```

Check memory:

```bash
free -h
```

Check network interfaces:

```bash
ip a
```

Check listening ports:

```bash
ss -tulpn
```

Check Docker containers:

```bash
docker ps
```

Check logs of a Docker container:

```bash
docker logs CONTAINER_NAME --tail=100
```

Check system services:

```bash
systemctl status SERVICE_NAME --no-pager
```

Check system logs:

```bash
journalctl -n 100 --no-pager
```

Edit a file:

```bash
nano /path/to/file
```

or:

```bash
vim /path/to/file
```

## Host filesystem

The host filesystem is mounted inside the container at:

```text
/host_root
```

Examples:

```bash
ls -la /host_root
cat /host_root/etc/os-release
ls -la /host_root/root
```

The terminal also uses `nsenter` to enter host namespaces, so many commands work as if they were executed directly on the host.

## Restart

Restart the service:

```bash
docker compose restart
```

Rebuild and restart:

```bash
docker compose up -d --build
```

## Stop

Stop the containers:

```bash
docker compose down
```

## Update

Pull the latest changes:

```bash
git pull
```

Rebuild and restart:

```bash
docker compose up -d --build
```

## Security recommendations

Use a strong password in `.env`.

Do not publish `.env`.

Do not leave the web terminal running longer than necessary.

After finishing maintenance, stop the containers:

```bash
docker compose down
```

Check that no rescue containers are still running:

```bash
docker ps
```

## Troubleshooting

### Port is already in use

Change the port in `.env`:

```env
TTYD_PORT=8765
```

Then restart:

```bash
docker compose up -d --build
```

### Cannot open the terminal by IP

Check that the container is running:

```bash
docker ps
```

Check logs:

```bash
docker compose logs -f
```

If direct access is blocked, use the Cloudflare tunnel logs:

```bash
docker logs rescue_webterm_tunnel --tail=100
```

### Login does not work

Check `.env`:

```bash
cat .env
```

Then restart:

```bash
docker compose restart
```

### Commands do not affect the host system

Make sure `compose.yaml` contains:

```yaml
privileged: true
pid: host
network_mode: host
```

Then recreate the containers:

```bash
docker compose down
docker compose up -d --build
```

### Docker command does not work

Make sure Docker socket is mounted in `compose.yaml`:

```yaml
volumes:
  - /var/run/docker.sock:/var/run/docker.sock
```

Then recreate the containers:

```bash
docker compose down
docker compose up -d --build
```

## License

Use at your own risk.
