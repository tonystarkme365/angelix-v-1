#!/usr/bin/env python3
"""
Minimal Godot MCP WebSocket client (no external deps).
Talks to the Godot Editor MCP plugin at ws://127.0.0.1:6550.

Protocol (from addons/godot_mcp/websocket_server.gd):
  send: {"id": "...", "command": "<name>", "params": {...}}
  recv: {"id": "...", "status": "success"|"error", "data": {...}, "error": {...}}

Usage:
  python godot_mcp_client.py call <command> [params_json]
  python godot_mcp_client.py handshake
  python godot_mcp_client.py run_project [scene_path] [--frozen]
  python godot_mcp_client.py stop
  python godot_mcp_client.py runtime [params_json]
  python godot_mcp_client.py screenshot <out.png> [max_width]
  python godot_mcp_client.py exec "<gdscript>"
  python godot_mcp_client.py click <x> <y>
"""
import sys
import os
import json
import socket
import base64
import hashlib
import struct
import time
import uuid

HOST = "127.0.0.1"
PORT = 6550


class WSClient:
    def __init__(self, host=HOST, port=PORT, timeout=60.0):
        self.sock = socket.create_connection((host, port), timeout=timeout)
        self.sock.settimeout(timeout)
        self._handshake(host, port)

    def _handshake(self, host, port):
        key = base64.b64encode(os.urandom(16)).decode()
        req = (
            "GET / HTTP/1.1\r\n"
            f"Host: {host}:{port}\r\n"
            "Upgrade: websocket\r\n"
            "Connection: Upgrade\r\n"
            f"Sec-WebSocket-Key: {key}\r\n"
            "Sec-WebSocket-Version: 13\r\n"
            "\r\n"
        )
        self.sock.sendall(req.encode())
        # read headers until blank line
        buf = b""
        while b"\r\n\r\n" not in buf:
            chunk = self.sock.recv(4096)
            if not chunk:
                raise RuntimeError("Handshake failed: connection closed")
            buf += chunk
        headers = buf.split(b"\r\n\r\n", 1)[0].decode(errors="replace")
        if "101" not in headers.split("\r\n", 1)[0]:
            raise RuntimeError("Handshake failed, no 101:\n" + headers)
        # any leftover bytes after headers belong to the first frame
        self._leftover = buf.split(b"\r\n\r\n", 1)[1]

    def _recv_exact(self, n):
        data = b""
        if getattr(self, "_leftover", b""):
            take = self._leftover[:n]
            self._leftover = self._leftover[len(take):]
            data += take
        while len(data) < n:
            chunk = self.sock.recv(n - len(data))
            if not chunk:
                raise RuntimeError("Connection closed while reading")
            data += chunk
        return data

    def _send_frame(self, payload: bytes, opcode=0x1):
        header = bytearray()
        header.append(0x80 | opcode)
        mask = os.urandom(4)
        ln = len(payload)
        if ln < 126:
            header.append(0x80 | ln)
        elif ln < 65536:
            header.append(0x80 | 126)
            header += struct.pack(">H", ln)
        else:
            header.append(0x80 | 127)
            header += struct.pack(">Q", ln)
        header += mask
        masked = bytes(b ^ mask[i % 4] for i, b in enumerate(payload))
        self.sock.sendall(bytes(header) + masked)

    def _recv_frame(self):
        b1, b2 = self._recv_exact(2)
        opcode = b1 & 0x0F
        masked = b2 & 0x80
        ln = b2 & 0x7F
        if ln == 126:
            ln = struct.unpack(">H", self._recv_exact(2))[0]
        elif ln == 127:
            ln = struct.unpack(">Q", self._recv_exact(8))[0]
        mask = self._recv_exact(4) if masked else None
        payload = self._recv_exact(ln) if ln else b""
        if mask:
            payload = bytes(b ^ mask[i % 4] for i, b in enumerate(payload))
        return opcode, payload

    def recv_message(self):
        """Return text payload, handling ping/close and fragmentation."""
        data = b""
        while True:
            opcode, payload = self._recv_frame()
            if opcode == 0x9:  # ping -> pong
                self._send_frame(payload, opcode=0xA)
                continue
            if opcode == 0x8:  # close
                raise RuntimeError("Server closed connection")
            if opcode in (0x1, 0x2, 0x0):
                data += payload
                # FIN check: we read first byte w/ FIN in b1; simplified: treat
                # payload complete when no more immediate frames. Good enough
                # for this plugin (single-frame responses).
                return data.decode("utf-8", errors="replace")

    def call(self, command, params=None, wait=60.0):
        mid = str(uuid.uuid4())
        msg = {"id": mid, "command": command, "params": params or {}}
        self._send_frame(json.dumps(msg).encode())
        deadline = time.time() + wait
        while time.time() < deadline:
            text = self.recv_message()
            try:
                resp = json.loads(text)
            except Exception:
                continue
            if resp.get("id") == mid:
                return resp
        raise TimeoutError(f"No response for {command}")

    def close(self):
        try:
            self._send_frame(b"", opcode=0x8)
        except Exception:
            pass
        try:
            self.sock.close()
        except Exception:
            pass


def _print(obj):
    print(json.dumps(obj, indent=2, ensure_ascii=False))


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(2)
    cmd = sys.argv[1]
    c = WSClient()
    try:
        if cmd == "handshake":
            _print(c.call("mcp_handshake", {"server_version": "kilo-python-client"}))
        elif cmd == "heartbeat":
            _print(c.call("heartbeat"))
        elif cmd == "run_project":
            params = {}
            if len(sys.argv) > 2 and not sys.argv[2].startswith("--"):
                params["scene_path"] = sys.argv[2]
            if "--frozen" in sys.argv:
                params["frozen"] = True
            _print(c.call("run_project", params, wait=90))
        elif cmd == "stop":
            _print(c.call("stop_project"))
        elif cmd == "runtime":
            params = json.loads(sys.argv[2]) if len(sys.argv) > 2 else {"select": "auto"}
            _print(c.call("get_runtime_state", params))
        elif cmd == "screenshot":
            out = sys.argv[2] if len(sys.argv) > 2 else "screenshots/mcp_proof.png"
            mw = int(sys.argv[3]) if len(sys.argv) > 3 else 900
            resp = c.call("capture_game_screenshot", {"max_width": mw})
            data = resp.get("result", resp.get("data", {}))
            b64 = data.get("image_base64")
            if not b64:
                _print(resp)
                sys.exit(1)
            os.makedirs(os.path.dirname(out) or ".", exist_ok=True)
            with open(out, "wb") as f:
                f.write(base64.b64decode(b64))
            print(f"Saved {out} ({data.get('width')}x{data.get('height')})")
        elif cmd == "exec":
            code = sys.argv[2]
            if code.startswith("@"):
                with open(code[1:], "r", encoding="utf-8") as f:
                    code = f.read()
            _print(c.call("exec_run", {"source": code}, wait=60))
        elif cmd == "click":
            x = float(sys.argv[2]); y = float(sys.argv[3])
            inputs = [{
                "type": "mouse",
                "button": "left",
                "x": x, "y": y,
                "start_ms": 0,
                "duration_ms": 80,
            }]
            _print(c.call("execute_input_sequence", {"inputs": inputs}, wait=60))
        elif cmd == "call":
            name = sys.argv[2]
            params = json.loads(sys.argv[3]) if len(sys.argv) > 3 else {}
            _print(c.call(name, params))
        else:
            print(f"Unknown command: {cmd}")
            sys.exit(2)
    finally:
        c.close()


if __name__ == "__main__":
    main()
