"""Автоматически завершает первоначальный мастер настройки AdGuard Home."""
import json
import os
import time
import urllib.error
import urllib.request

host = "http://adguard"
setup = f"{host}:{os.environ['ADGUARD_SETUP_PORT']}"
web_port = int(os.environ["ADGUARD_INTERNAL_WEB_PORT"])
dns_port = int(os.environ["ADGUARD_INTERNAL_DNS_PORT"])

# AdGuard Home после настройки отвечает через основной порт; при повторном
# старте настройка уже выполнена и повторно отправлять её не нужно.
for attempt in range(120):
    try:
        with urllib.request.urlopen(f"{host}:{web_port}/control/status", timeout=3):
            print("AdGuard Home уже настроен.")
            raise SystemExit(0)
    except urllib.error.HTTPError:
        print("AdGuard Home уже настроен.")
        raise SystemExit(0)
    except (urllib.error.URLError, TimeoutError, OSError):
        pass

    try:
        with urllib.request.urlopen(f"{setup}/control/install/get_addresses", timeout=3):
            body = {
                "web": {"ip": "0.0.0.0", "port": web_port},
                "dns": {"ip": "0.0.0.0", "port": dns_port},
                "username": os.environ["DE_ADMIN_LOGIN"],
                "password": os.environ["DE_ADMIN_PASS"],
                "language": "ru",
            }
            request = urllib.request.Request(
                f"{setup}/control/install/configure",
                data=json.dumps(body).encode("utf-8"),
                headers={"Content-Type": "application/json"},
                method="POST",
            )
            try:
                with urllib.request.urlopen(request, timeout=15) as response:
                    print("Первоначальная настройка AdGuard Home завершена:", response.status)
                    raise SystemExit(0)
            except urllib.error.HTTPError as error:
                if error.code == 409:
                    print("AdGuard Home уже настроен.")
                    raise SystemExit(0)
                raise
    except (urllib.error.URLError, TimeoutError, OSError):
        time.sleep(3)

raise SystemExit("Не удалось автоматически настроить AdGuard Home. Проверьте журналы контейнеров.")
