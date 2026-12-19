"""Manage only this checkout's local services. Shared with backend verification."""
import argparse
import fcntl
import json
import os
from pathlib import Path
import secrets
import signal
import socket
import subprocess
import sys
import tempfile
import time
from urllib.error import HTTPError
from urllib.request import build_opener, ProxyHandler, Request, urlopen
import uuid
import webbrowser

ROOT = Path(__file__).resolve().parents[2]
STATE = ROOT / "build/backend"
PROJECT = "demo-repasar"
HOST = "127.0.0.1"
PORTS = {"auth": 9099, "firestore": 8180}
FIREBASE = ["--project", PROJECT, "--only", "auth,firestore", "--config", "firebase.emulators.json"]
COMMANDS = {
    "firebase": ["firebase", "emulators:start", *FIREBASE],
    "api": ["pnpm", "--filter", "repasar-api", "run", "dev:emulator"],
    "admin": ["pnpm", "--filter", "repasar-admin", "run", "dev:emulator", "--port", "3000"],
    # Only with `start --stripe`: forwards the sandbox's webhooks to the API.
    "stripe": ["stripe", "listen", "--events",
               "checkout.session.completed,checkout.session.async_payment_succeeded,charge.refunded",
               "--forward-to", f"http://{HOST}:8080/webhooks/stripe"],
}
SERVICE_PORTS = {"api": 8080, "admin": 3000}
URLS = {"api": "http://127.0.0.1:8080/health", "admin": "http://127.0.0.1:3000/"}
http = build_opener(ProxyHandler({}))

# `start --stripe` reads the sandbox key from here (ignored by Git).
STRIPE_ENV = ROOT / "services/api/.env.local"
WEB_ORIGIN = "http://localhost:5111"
# Local prices in euro cents. Production sets PREMIUM_OFFERS where it deploys.
LOCAL_PRICES = {"mercancias": 3000, "scs_enfermero": 1000, "scs_celador": 800}


def listening(port):
    try:
        with socket.create_connection((HOST, port), timeout=0.5):
            return True
    except OSError:
        return False


def demo_running():
    # A listening port alone might belong to a different project.
    try:
        locator = Path(tempfile.gettempdir()) / f"hub-{PROJECT}.json"
        origins = json.loads(locator.read_text())["origins"]
        origin = next(url for url in origins if url.startswith(f"http://{HOST}:")
                      and url.split(":")[-1].isdigit())
        with http.open(origin + "/emulators", timeout=1) as response:
            hub = json.load(response)
        return all(hub[key]["host"] == HOST and hub[key]["port"] == port and listening(port)
                   for key, port in PORTS.items())
    except (OSError, ValueError, StopIteration, KeyError, TypeError):
        return False


def ready(name):
    if name == "firebase":
        return demo_running()
    if name == "stripe":
        log = STATE / "stripe.log"
        return log.exists() and "Ready!" in log.read_text(errors="replace")
    try:
        with http.open(URLS[name], timeout=2) as response:
            return response.status == 200
    except OSError:
        return False


def owned(name):
    # A random marker on our group leader protects against stale PID files
    # and PID reuse. Never signal a process just because it owns a port.
    try:
        pid, marker = (STATE / (name + ".pid")).read_text().split()
        pid = int(pid)
        if pid > 1 and os.getpgid(pid) == pid:
            command = subprocess.check_output(
                ["ps", "-ww", "-p", str(pid), "-o", "command="], text=True
            )
            if command.strip().endswith(f"services.py _serve {name} {marker}"):
                return pid
    except (OSError, ValueError, subprocess.CalledProcessError):
        pass
    return None


def stop(name):
    pid = owned(name)
    if not pid:
        return
    print(f"Stopping {name} ({pid})")
    os.killpg(pid, signal.SIGTERM)
    for _ in range(60):
        if not owned(name):
            (STATE / (name + ".pid")).unlink(missing_ok=True)
            return
        time.sleep(0.2)
    raise SystemExit(f"{name} did not exit. Check {STATE}/{name}.log")


def stripe_settings():
    """The API's Stripe settings for `start --stripe`, checked against the CLI's sandbox."""
    name = STRIPE_ENV.relative_to(ROOT)
    if not STRIPE_ENV.exists():
        raise SystemExit(f"Create {name} with STRIPE_SECRET_KEY=sk_test_… from your Stripe sandbox.")
    values = {}
    for line in STRIPE_ENV.read_text().splitlines():
        key, separator, value = line.strip().partition("=")
        if separator and not key.startswith("#"):
            values[key.strip()] = value.strip().strip("'\"")
    secret = values.get("STRIPE_SECRET_KEY", "")
    if not secret.startswith("sk_test_"):
        raise SystemExit(f"STRIPE_SECRET_KEY in {name} must be a sandbox key (sk_test_…).")
    try:
        cli = json.loads(subprocess.check_output(
            ["stripe", "get", "/v1/account"], text=True, stderr=subprocess.DEVNULL))["id"]
        webhook = subprocess.check_output(
            ["stripe", "listen", "--print-secret"], text=True, stderr=subprocess.DEVNULL).strip()
    except (subprocess.CalledProcessError, ValueError, KeyError):
        raise SystemExit("The Stripe CLI is not logged in. Run `stripe login` and choose the sandbox.")
    try:
        request = Request("https://api.stripe.com/v1/account",
                          headers={"Authorization": "Bearer " + secret})
        with urlopen(request, timeout=15) as response:
            account = json.load(response)["id"]
    except HTTPError:
        raise SystemExit(f"Stripe rejected STRIPE_SECRET_KEY in {name}.")
    # Webhooks only reach the API if both use the same sandbox.
    if account != cli:
        raise SystemExit(f"STRIPE_SECRET_KEY in {name} and `stripe login` are different "
                         "sandboxes. Copy the key from the sandbox the CLI uses.")
    offers = {bank: {"eurCents": cents,
                     "successUrl": f"{WEB_ORIGIN}/?checkout=success",
                     "cancelUrl": f"{WEB_ORIGIN}/?checkout=cancel"}
              for bank, cents in LOCAL_PRICES.items()}
    return {"STRIPE_SECRET_KEY": secret, "STRIPE_WEBHOOK_SECRET": webhook,
            "PREMIUM_OFFERS": values.get("PREMIUM_OFFERS") or json.dumps(offers)}


def start(with_stripe=False):
    if with_stripe:
        stripe_settings()  # Fail before starting anything.
        if owned("api") and not owned("stripe"):
            raise SystemExit("The API is running without Stripe. Run "
                             "./tool/agent/backend.sh stop first.")
        os.environ["REPASAR_LOCAL_STRIPE"] = "1"
    else:
        os.environ.pop("REPASAR_LOCAL_STRIPE", None)
    started = []
    try:
        for name in COMMANDS:
            if name == "stripe" and not with_stripe:
                continue
            if name == "firebase" and demo_running():
                continue
            if owned(name):
                if ready(name):
                    continue
                raise SystemExit(f"{name} is unhealthy. Inspect logs and stop before restarting.")
            ports = PORTS.values() if name == "firebase" else [SERVICE_PORTS[name]] if name in SERVICE_PORTS else []
            for port in ports:
                if listening(port):
                    raise SystemExit(f"Port {port} is already in use. Leaving it alone.")
            log = STATE / (name + ".log")
            marker = secrets.token_hex(16)
            print(f"Starting {name}, logging to {log}", flush=True)
            with log.open("w") as output:
                process = subprocess.Popen(
                    [sys.executable, __file__, "_serve", name, marker], cwd=ROOT,
                    stdin=subprocess.DEVNULL, stdout=output, stderr=subprocess.STDOUT,
                    start_new_session=True,
                )
            (STATE / (name + ".pid")).write_text(f"{process.pid} {marker}\n")
            started.append(name)
            deadline = time.monotonic() + 90
            while not ready(name):
                if process.poll() is not None or time.monotonic() > deadline:
                    raise SystemExit(f"Cannot start {name}. See {log}")
                time.sleep(0.4)
    except BaseException:
        for name in reversed(started):
            stop(name)
        raise


def checkout(bank):
    """Buy Premium for a new guest in the sandbox and wait until the webhook grants it."""
    if not (owned("stripe") and ready("api")):
        raise SystemExit("Start the backend with ./tool/agent/backend.sh start --stripe first.")

    def post(url, body, headers=None):
        request = Request(url, data=json.dumps(body).encode(), method="POST", headers={
            "content-type": "application/json", "connect-protocol-version": "1",
            "origin": WEB_ORIGIN, **(headers or {})})
        try:
            with http.open(request, timeout=30) as response:
                return json.load(response), response.headers.get("set-cookie", "")
        except HTTPError as error:
            raise SystemExit(f"{url.rsplit('/', 1)[-1]} failed: {error.code} {error.read().decode()}")

    def rpc(service, method, body, headers=None):
        return post(f"http://{HOST}:8080/repasar.api.services.{service.lower()}.v1."
                    f"{service}Service/{method}", body, headers)

    guest, _ = post(f"http://{HOST}:9099/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo",
                    {"returnSecureToken": True})
    device = {"key": str(uuid.uuid4()), "kind": "DEVICE_KIND_LAPTOP",
              "platform": "web", "name": "Local checkout"}
    opened, cookie = rpc("Sessions", "Open", {"device": device, "bankId": bank},
                         {"authorization": "Bearer " + guest["idToken"]})
    if "session" not in opened:
        raise SystemExit(f"Open did not return a session: {opened}")
    session = {"cookie": cookie.split(";")[0]}
    order, _ = rpc("Billing", "CreateCheckout", {
        "requestId": str(uuid.uuid4()), "bankId": bank, "productId": "premium"}, session)
    print(f"Guest {guest['localId']}, order {order['orderId']}")
    print(f"Pay with card 4242 4242 4242 4242, any future date and any CVC:\n{order['checkoutUrl']}",
          flush=True)
    webbrowser.open(order["checkoutUrl"])
    deadline = time.monotonic() + 15 * 60
    while time.monotonic() < deadline:
        grants, _ = rpc("Entitlements", "GetEntitlements", {"bankId": bank}, session)
        if grants.get("grants"):
            print("Premium granted:", json.dumps(grants["grants"][0]))
            return 0
        time.sleep(2)
    raise SystemExit(f"No grant after 15 minutes. Check {STATE}/stripe.log and api.log.")


def main():
    os.chdir(ROOT)
    # Android Studio includes a JDK on macOS, even if /usr/bin/java is a stub.
    jdk = Path("/Applications/Android Studio.app/Contents/jbr/Contents/Home")
    if not os.environ.get("JAVA_HOME") and (jdk / "bin/java").exists():
        os.environ["JAVA_HOME"] = str(jdk)
    if os.environ.get("JAVA_HOME"):
        os.environ["PATH"] = os.environ["JAVA_HOME"] + "/bin:" + os.environ["PATH"]
    if sys.argv[1:2] == ["_serve"]:
        # Keep the group leader alive until its child finishes shutting down.
        signal.signal(signal.SIGTERM, lambda *_: None)
        for key in ("STRIPE_SECRET_KEY", "STRIPE_WEBHOOK_SECRET", "PREMIUM_OFFERS", "SMTP_URL", "API_SECRET"):
            os.environ.pop(key, None)
        if sys.argv[2] == "api" and os.environ.pop("REPASAR_LOCAL_STRIPE", None) == "1":
            os.environ.update(stripe_settings())
        os.environ.update(HOST=HOST, PORT="8080", NEXT_TELEMETRY_DISABLED="1")
        os.environ.setdefault("WEB_ORIGINS", "http://localhost:5111,http://localhost:5112")
        raise SystemExit(subprocess.call(COMMANDS[sys.argv[2]]))

    if sys.argv[1:2] == ["seed"]:
        if not demo_running():
            raise SystemExit("Start demo-repasar with ./tool/agent/backend.sh start before seeding.")
        return subprocess.call(["pnpm", "--filter", "@repasar/user-repositories", "run", "seed:emulator", *sys.argv[2:]])
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=["start", "status", "stop", "logs", "test", "checkout"])
    parser.add_argument("bank", nargs="?", help="checkout: the catalog bank to buy")
    parser.add_argument("--stripe", action="store_true",
                        help="start: use the Stripe sandbox in services/api/.env.local")
    arguments = parser.parse_args()
    command = arguments.command
    if command == "checkout":
        if arguments.bank not in LOCAL_PRICES:
            parser.error(f"checkout needs a bank: {', '.join(LOCAL_PRICES)}")
        return checkout(arguments.bank)
    STATE.mkdir(parents=True, exist_ok=True)
    with (STATE / "lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        if command == "test":
            if demo_running():
                print("Reusing local demo-repasar emulators", flush=True)
                return subprocess.call(["./tool/backend/test.sh"])
            if any(listening(port) for port in PORTS.values()):
                raise SystemExit("Expected the demo-repasar Auth and Firestore emulators.")
            return subprocess.call(["firebase", "emulators:exec", *FIREBASE, "./tool/backend/test.sh"])
        if command == "stop":
            for name in reversed(COMMANDS):
                stop(name)
        if command == "logs":
            for log in sorted(STATE.glob("*.log")):
                print(f"--- {log.name} ---")
                print("\n".join(log.read_text(errors="replace").splitlines()[-30:]))
            return
        if command == "start":
            start(arguments.stripe)
        for name in COMMANDS:
            pid = owned(name)
            if name == "stripe" and not pid:
                continue
            if pid:
                state = f"running ({pid})" if ready(name) else f"unhealthy ({pid})"
            elif name == "firebase" and demo_running():
                state = "external (reused)"
            else:
                state = "stopped"
            target = URLS.get(name) or (PROJECT if name == "firebase" else "sandbox webhooks to the API")
            print(f"{name}: {state}  {target}")


if __name__ == "__main__":
    try:
        sys.exit(main())
    except FileNotFoundError as error:
        sys.exit(f"Missing {error.filename}. Check the backend prerequisites in tool/agent/README.md.")
