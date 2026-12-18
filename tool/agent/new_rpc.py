"""Add a protected unary method to a registered v1 service."""
import argparse
from pathlib import Path
import re
import subprocess
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "backend"))
from generate import API, buf, generate


def insert_once(text, pattern, replacement):
    if len(re.findall(pattern, text, re.MULTILINE)) != 1:
        raise SystemExit(f"Expected one insertion point for {pattern}. Check the service layout.")
    return re.sub(pattern, replacement, text, flags=re.MULTILINE)


def scaffold(service, method):
    if not re.fullmatch("[a-z][a-z0-9_]*", service) or not re.fullmatch("[A-Z][a-z][A-Za-z0-9]*", method):
        raise SystemExit("Expected an existing service and a PascalCase method, e.g. accounts UpdateProfile")
    namespace = f"repasar/api/services/{service}/v1"
    folder = API / "proto" / namespace
    definition = folder / "service.proto"
    handler = API / "src/services" / service / "service.ts"
    tests = API / "test/routes.test.ts"
    exports = API / "client/dart/lib/repasar_api_client.dart"
    if not definition.is_file() or not handler.is_file():
        raise SystemExit(f"No registered v1 service named {service}")
    originals = {path: path.read_text() for path in (definition, handler, tests, exports)}
    proto = originals[definition]
    match = re.search(r"^service (\w+)Service \{", proto, re.MULTILINE)
    if not match or f"router.service({match[1]}Service," not in (API / "src/connect.ts").read_text():
        raise SystemExit("Register the service in src/connect.ts first.")
    title = match[1]
    snake = re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", method)
    snake = re.sub(r"([A-Z]+)([A-Z][a-z])", r"\1_\2", snake).lower()
    member = method[0].lower() + method[1:]
    messages = folder / (snake + ".proto")
    if messages.exists() or messages.is_symlink() or f'"{method}"' in originals[tests]:
        raise SystemExit(f"Method or message file already exists for {method}")
    proto = insert_once(proto, "^service ", f'import "{namespace}/{snake}.proto";\n\nservice ')
    proto = insert_once(proto, r"^}$", f"  rpc {method}({method}Request) returns ({method}Response);\n}}")
    source = originals[handler]
    if "ConnectError" not in source:
        source = 'import { Code, ConnectError } from "@connectrpc/connect";\n' + source
    source = insert_once(source, r"^  };\n}\s*\Z", f'''    {member}() {{
      // TODO: implement {title}Service.{method}.
      throw new ConnectError("Not implemented", Code.Unimplemented);
    }},
  }};
}}
''')
    export = f"export 'gen/{namespace}/{snake}.pb.dart';"
    dart = insert_once(originals[exports], f"^export 'gen/{namespace}/service\\.connect\\.client\\.dart';$",
                       lambda match: export + "\n" + match[0])
    tests_text = insert_once(originals[tests], rf"^  {title}: \[",
                             lambda match: match[0] + f'"{method}", ')
    tests_text += f'''
integration("{title}Service.{method} requires a session and awaits implementation", async (t) => {{
  const {{ guest, rpc }} = await setup(t, true);
  const account = await guest();
  // TODO: replace this expectation with the successful response and failure cases.
  const result = await rpc("{method}", {{}}, account.cookie);
  assert.equal(result.statusCode, 501);
}});
'''
    with messages.open("x") as stream:
        stream.write(f"""syntax = "proto3";

package {namespace.replace("/", ".")};

message {method}Request {{}}

message {method}Response {{}}
""")
    try:
        definition.write_text(proto)
        buf("format", "-w", definition)
        buf("format", "-w", messages)
        buf("lint")
        handler.write_text(source)
        tests.write_text(tests_text)
        exports.write_text(dart)
        generate()
    except BaseException:
        for path, content in originals.items():
            path.write_text(content)
        messages.unlink()
        raise
    print(f"Added {title}Service.{method}. Complete {messages}, {handler} and {tests}.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("service")
    parser.add_argument("method")
    args = parser.parse_args()
    try:
        scaffold(args.service, args.method)
    except subprocess.CalledProcessError as error:
        sys.exit(error.returncode)
