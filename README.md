# TaskMate Infrastructure — Server Configuration Repository

Dokumentasi dan repositori konfigurasi server (seluruh kredensial telah **disamarkan / redacted**) untuk Capstone Project Mata Kuliah **Sistem Operasi** — Universitas Dian Nuswantoro (UDINUS).

## Identitas Proyek

| Atribut | Nilai |
|---|---|
| Nama | Muhammad Syafi Al Hawariy |
| NIM | `A11.2025.16507` |
| Kelas | `A11.4302` |
| Dosen | Adhitya Nugraha, S.Kom, M.CS |
| Sistem Operasi Server | Ubuntu Server 26.04.1 LTS (VirtualBox) |
| Hostname | `sisop` |
| IP Host-Only VM (`enp0s8`) | `192.168.165.7/24` |
| IP PC Host (VirtualBox Host-Only) | `192.168.165.1/24` |
| IP NAT Outbound (`enp0s3`) | `10.0.2.15/24` |
| Domain Internal | `taskmate.local` |

## Arsitektur Layanan

| Layanan | Perangkat Lunak | Port | Akses / Subdomain |
|---|---|---|---|
| Web App Utama | Apache2 (Reverse Proxy) + Python 3 (`systemd`) | `80/tcp` → `127.0.0.1:8000` | `http://taskmate.local`, `http://www.taskmate.local` |
| Panel Admin | Apache2 VirtualHost terpisah | `80/tcp` → `/superadmin/` | `http://admin.taskmate.local` |
| DNS Server | BIND9 | `53/tcp`, `53/udp` | `ns1.taskmate.local` (`192.168.165.7`) |
| Database Aplikasi | SQLite3 (`taskmate.sqlite3`) & MySQL 8.4 (`taskmateDB`) | `3306/tcp` (localhost only) | Local only |
| FTP Server | vsftpd (chrooted ke `/var/www/html/ftp-files`) | `21/tcp`, `40000-40100/tcp` | `ftp://ftp.taskmate.local` (`ftpuser`) |
| Mail Server (SMTP) | Postfix (`mail.taskmate.local`) | `25/tcp` | Domain internal `@taskmate.local` |
| Mail Server (IMAP) | Dovecot 2.4.2 | `143/tcp`, `993/tcp` | `budi@taskmate.local`, `ani@taskmate.local` |
| Webmail Client | Roundcube (SQLite3) | `80/tcp` | `http://webmail.taskmate.local` |
| Firewall | UFW | Default deny incoming | Hanya port layanan esensial |
| Anti Brute-Force | Fail2ban | - | `sshd`, `vsftpd`, `postfix`, `dovecot`, `apache-auth` |
| Remote Admin | OpenSSH (Ed25519 key-only) | `22/tcp` | `AllowUsers syafihwry`, no root, no password |
| Automated Backup | Cron + Python SQLite API + `mysqldump` | - | Harian pukul `02:00` → `/var/backups/taskmate/` |

## Struktur Repositori

```text
server-configs-repo/
├── apache2/
│   ├── taskmate.local.conf
│   ├── admin.taskmate.local.conf
│   ├── webmail.taskmate.local.conf
│   └── servername.conf
├── backup/
│   ├── backup-taskmate.sh
│   └── cron.txt
├── bind/
│   ├── named.conf.local
│   ├── named.conf.options
│   └── db.taskmate.local
├── dovecot/
│   ├── dovecot.conf
│   └── 99-taskmate.conf
├── fail2ban/
│   └── jail.local
├── mysql/
│   └── my.cnf.redacted
├── postfix/
│   └── main.cf
├── roundcube/
│   └── config.inc.php.redacted
├── ssh/
│   └── 01-hardening.conf
├── systemd/
│   ├── taskmate.service
│   └── taskmate.env.example
├── ufw/
│   └── ufw-rules.txt
├── vsftpd/
│   ├── vsftpd.conf
│   └── vsftpd.userlist
└── README.md
```

## Kebijakan Keamanan (Redaction)

Seluruh nilai sensitif pada repositori ini telah disamarkan menggunakan placeholder:
- `<REDACTED_PASSWORD>`
- `<REDACTED_DES_KEY>`
- `<REDACTED_SECRET>`

**Jangan pernah** menyimpan password asli, SSH private key (`id_ed25519_sisop`), maupun file environment `/etc/taskmate/taskmate.env` ke dalam repositori Git.

## Perintah Operasional (Runbook Ringkas)

```bash
# Cek status seluruh layanan utama
sudo systemctl status named apache2 taskmate mysql vsftpd postfix dovecot fail2ban cron ssh

# Uji konfigurasi layanan
sudo named-checkconf && sudo named-checkzone taskmate.local /etc/bind/db.taskmate.local
sudo apache2ctl configtest
sudo postfix check
sudo doveconf -n
sudo sshd -t

# Cek keamanan (hardening)
sudo ufw status verbose
sudo fail2ban-client status
sudo fail2ban-client status sshd

# Uji backup manual
sudo /usr/local/bin/backup-taskmate.sh
sudo ls -lh /var/backups/taskmate/
```

## Akses SSH (Key-Only)

```powershell
ssh -i "$env:USERPROFILE\.ssh\id_ed25519_sisop" syafihwry@192.168.165.7
```
