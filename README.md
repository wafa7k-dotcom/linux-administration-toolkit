# Linux Administration Toolkit

Two parts of a system administration project: Bash scripts for daily admin tasks, and a
load-balanced web setup on three Ubuntu servers.

## 1. Bash scripts (`scripts/`)

| Script | Purpose | Usage |
|---|---|---|
| `backup.sh` | Timestamped backup, encrypted with GPG (AES-256), optional email | `./backup.sh [source_dir] [backup_dir]` |
| `user_activity.sh` | Saves a user's entries from `/var/log/auth.log` to `~/ActivitiesLog.txt` | `sudo ./user_activity.sh` |
| `top_processes.sh` | Lists a user's processes by memory use | `./top_processes.sh <username> [count]` |
| `port_check.sh` | Shows whether a local port is listening | `./port_check.sh <port>` |

```bash
chmod +x scripts/*.sh
./scripts/port_check.sh 22
```

To email the backup, set the address first: `export BACKUP_EMAIL=you@example.com`.
This needs a configured `mail` command.

## 2. Web servers behind a load balancer (`load-balancer/`)

```text
             client
               |
   Server 1: NGINX load balancer (192.168.100.15)
        |                      |
Server 2: NGINX         Server 3: Apache
(192.168.100.16)        (192.168.100.150)
```

- Three Ubuntu virtual machines in VMware with static IPs (`netplan-static-ip.yaml`).
- Round-robin balancing with failover (`nginx-load-balancer.conf`).

Set up the backends:

```bash
# Server 2
sudo apt install nginx -y
echo "Hello from NGINX server" | sudo tee /var/www/html/index.html

# Server 3
sudo apt install apache2 -y
echo "Hello from Apache server" | sudo tee /var/www/html/index.html
```

On Server 1, install NGINX, copy `nginx-load-balancer.conf` to
`/etc/nginx/sites-available/default`, then:

```bash
sudo nginx -t && sudo systemctl restart nginx
curl http://192.168.100.15    # repeat: the two backends answer in turn
```

To test failover, run `sudo systemctl stop apache2` on Server 3. Requests keep working
and only Server 2 answers. Start Apache again and both servers share the traffic.

## About

University team project for a system administration course, by Layla Aldahami (team
leader), Wajd Aljamal, Wafaa Alluhidan and Wareef Alsuwayeh.

Compared with the submitted version, the scripts were cleaned up: the email address is now a setting,
the unencrypted archive is removed after encryption, `top_processes.sh` lists only the
chosen user's processes, and `user_activity.sh` reports an empty result correctly.
