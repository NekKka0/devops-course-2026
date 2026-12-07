#!/usr/bin/env bash
# Аудит конфигурации devops-vm (ПР №5–8)
set -uo pipefail
PASS=0
FAIL=0

check() {
    local desc="$1" expected="$2" actual="$3"
    if [[ "$actual" == "$expected" ]]; then
        echo "  [OK]   $desc"
        PASS=$((PASS + 1))
    else
        echo "  [FAIL] $desc (ожидалось: '$expected', получено: '$actual')"
        FAIL=$((FAIL + 1))
    fi
}

echo "Аудит конфигурации: $(hostname -f), $(date '+%Y-%m-%d %H:%M')"

echo "[1] SSH"
check "Вход root запрещён" "no" "$(sudo sshd -T | awk '/^permitrootlogin/{print $2}')"
check "Парольная аутентификация отключена" "no" "$(sudo sshd -T | awk '/^passwordauthentication/{print $2}')"
check "Порт SSH 2222" "2222" "$(sudo sshd -T | awk '/^port/{print $2}')"
check "Разрешён только devops" "devops" "$(sudo sshd -T | awk '/^allowusers/{print $2}')"

echo "[2] UFW"
check "UFW активен" "active" "$(sudo ufw status | awk 'NR==1{print $2}')"
check "Правило 2222" "2222/tcp" "$(sudo ufw status | awk '/2222\/tcp/{print $1; exit}')"

echo "[3] Nginx"
check "Синтаксис Nginx" "ok" "$(sudo nginx -t 2>&1 | grep -q 'syntax is ok' && echo ok || echo fail)"
check "HTTP health через Nginx" "200" "$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1/health)"

echo "[4] Docker"
check "Docker активен" "active" "$(systemctl is-active docker)"
check "Контейнер приложения запущен" "running" "$(docker inspect -f '{{.State.Status}}' devops-ci-app 2>/dev/null || echo missing)"
check "Порт 5000 только loopback" "127.0.0.1" "$(sudo ss -tln | awk '/:5000 /{print $4}' | cut -d: -f1 | head -1)"

echo
echo "Итог: PASS=$PASS FAIL=$FAIL"
[[ $FAIL -eq 0 ]]
