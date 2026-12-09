# Настройка сервера devops-vm

Документ описывает воспроизведение конфигурации, полученной в практических работах №5–7.

## 1. Виртуальная машина

- Имя: `devops-vm`.
- ОС: Ubuntu Server 26.04.
- Адаптер 1: NAT, проброс `127.0.0.1:2222 -> 22` (после hardening `2222 -> 2222`).
- Адаптер 2: Host-only, адрес `192.168.56.101`.

## 2. Пользователи

- `student` — первичная учётная запись, созданная установщиком.
- `devops` — административная учётная запись, входит в группу `sudo`.
- Вход по SSH разрешён только `devops`.

## 3. SSH

Конфигурация размещена в `/etc/ssh/sshd_config.d/99-hardening.conf`:

```text
Port 2222
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
PermitEmptyPasswords no
MaxAuthTries 3
LoginGraceTime 30
AllowUsers devops
X11Forwarding no
ClientAliveInterval 300
ClientAliveCountMax 2
```

Ключ администратора: `~/.ssh/devops_vm_p5` на хосте, открытая часть — в `/home/devops/.ssh/authorized_keys` с правами 600.

## 4. UFW

```text
Default: deny incoming, allow outgoing
80/tcp   ALLOW
443/tcp  ALLOW
2222/tcp LIMIT
```

## 5. Снимки

- `01-clean-install`
- `02-keys-configured`
- `03-ssh-hardened`
- `04-nginx-https`
- `05-docker-compose`
- `06-before-kr2`
- `07-kr2`

## 6. Проверка

```bash
ssh devops
sudo sshd -T | grep -E 'port|permitrootlogin|passwordauthentication|allowusers'
sudo ufw status verbose
scripts/audit.sh
```
