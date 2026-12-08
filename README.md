## Web Server Migration Lab

A hands-on home lab project: build a WordPress server on Linux, protect it with automated backups and monitoring, then migrate it to a new server with no data loss.

Built on VMware Workstation Pro with Ubuntu Server 26.04 LTS virtual machines.

## 🗺️ Lab layout

| VM | Role |
| --- | --- |
| `web01` | Original WordPress server (Nginx, MariaDB, PHP 8.5-FPM) |
| `ubuntu-lab2` | Backup server: receives off-server copies of every backup |
| `web02` | New server: the site was migrated here and is now primary |
| `web03-v2v` | Copy of the server exported as OVF and imported again (V2V test) |

## 🔨 What I built, step by step

### 1. The web server
- Installed Nginx, MariaDB, PHP 8.5-FPM and WordPress on Ubuntu Server
- Gave the server a static IP with netplan and took a clean snapshot before each phase

### 2. Automated backups (`scripts/wp-backup.sh`)
- Dumps the WordPress database and archives the site files every night at 02:00 (root cron)
- Keeps 7 days of backups and deletes older ones automatically
- Copies every backup to a second server with `rsync` over SSH key authentication
- Logs each run to `/var/log/wp-backup.log`

### 3. Monitoring and self-healing (`scripts/health-check.sh`)
- Runs every 5 minutes from cron
- Checks that `nginx`, `mariadb` and `php8.5-fpm` are running, and restarts any that have stopped
- Checks that the website actually responds over HTTP
- Warns when disk usage reaches 80%
- Tested by stopping Nginx on purpose and confirming it came back on its own

### 4. Migration to a new server
- Restored the site on `web02` from the off-server backup only, to prove the backups really work
- Moved the original IP address to `web02` so users didn't need to change anything
- Rebuilt the backup and monitoring jobs on the new server

### 5. V2V (virtual-to-virtual) migration
- Exported the server as an OVF template and imported it as a new VM (`web03-v2v`)
- The same approach is used to move VMs between hypervisors, for example from VMware to Proxmox

## 💡 What I learned

- A backup only counts once you've restored from it. Restoring on a fresh server is the real test.
- Keeping a copy on a second server protects you when the first one fails completely.
- Small scripts plus cron cover a lot of everyday monitoring.
- Rebuilding a server by hand takes time and is easy to get wrong. Next step: automate it with Ansible.

## 🛠️ Tools

Ubuntu Server · VMware Workstation Pro · Nginx · MariaDB · PHP-FPM · WordPress · Bash · cron · rsync · SSH · netplan

## 🚀 Next steps

- [ ] Rebuild `web02` with an Ansible playbook
- [ ] Add HTTPS to Nginx
- [ ] Harden SSH and add a UFW firewall
- [ ] Move the VM to Proxmox
