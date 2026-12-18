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
from urllib.request import build_opener, ProxyHandler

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
}
URLS = {"api": "http://127.0.0.1:8080/health", "admin": "http://127.0.0.1:3000/"}
http = build_opener(ProxyHandler({}))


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


def start():
    started = []
    try:
        for name in COMMANDS:
            if name == "firebase" and demo_running():
                continue
            if owned(name):
                if ready(name):
                    continue
                raise SystemExit(f"{name} is unhealthy. Inspect logs and stop before restarting.")
            ports = PORTS.values() if name == "firebase" else [8080 if name == "api" else 3000]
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
        for key in ("STRIPE_SECRET_KEY", "SMTP_URL", "API_SECRET"):
            os.environ.pop(key, None)
        os.environ.update(HOST=HOST, PORT="8080", NEXT_TELEMETRY_DISABLED="1")
        os.environ.setdefault("WEB_ORIGINS", "http://localhost:5111,http://localhost:5112")
        raise SystemExit(subprocess.call(COMMANDS[sys.argv[2]]))

    if sys.argv[1:2] == ["seed"]:
        if not demo_running():
            raise SystemExit("Start demo-repasar with ./tool/agent/backend.sh start before seeding.")
        return subprocess.call(["pnpm", "--filter", "@repasar/user-repositories", "run", "seed:emulator", *sys.argv[2:]])
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=["start", "status", "stop", "logs", "test"])
    command = parser.parse_args().command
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
            start()
        for name in COMMANDS:
            pid = owned(name)
            if pid:
                state = f"running ({pid})" if ready(name) else f"unhealthy ({pid})"
            elif name == "firebase" and demo_running():
                state = "external (reused)"
            else:
                state = "stopped"
            print(f"{name}: {state}  {URLS.get(name, PROJECT)}")


if __name__ == "__main__":
    try:
        sys.exit(main())
    except FileNotFoundError as error:
        sys.exit(f"Missing {error.filename}. Check the backend prerequisites in tool/agent/README.md.")
