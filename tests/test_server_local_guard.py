"""The local API refuses requests a foreign website or rebound DNS name could send."""
import http.client
import json
import threading
from http.server import ThreadingHTTPServer

import pytest

from forge import server


@pytest.fixture()
def port():
    httpd = ThreadingHTTPServer(("127.0.0.1", 0), server.Handler)
    threading.Thread(target=httpd.serve_forever, daemon=True).start()
    try:
        yield httpd.server_port
    finally:
        httpd.shutdown()
        httpd.server_close()


def call(port, method, path, headers=None, body=None):
    conn = http.client.HTTPConnection("127.0.0.1", port, timeout=3)
    conn.request(method, path, body=body, headers=headers or {})
    res = conn.getresponse()
    data = res.read()
    conn.close()
    return res.status, json.loads(data or b"{}")


def test_same_origin_json_requests_still_work(port):
    host = f"127.0.0.1:{port}"
    assert call(port, "GET", "/api/projects", {"Host": host})[0] == 200
    status, body = call(port, "POST", "/api/nowhere",
                        {"Host": f"localhost:{port}", "Origin": f"http://localhost:{port}",
                         "Content-Type": "application/json; charset=utf-8"}, b"{}")
    assert status == 404 and body == {"error": "not found"}


@pytest.mark.parametrize("headers", [
    {"Host": "evil.example:9002"},                                  # DNS rebinding
    {"Host": "127.0.0.1", "Origin": "https://evil.example"},          # cross-site page
    {"Host": "127.0.0.1", "Content-Type": "text/plain"},              # no-preflight simple POST
    {"Host": "127.0.0.1"},                                            # no content type
])
def test_foreign_or_simple_posts_are_refused_before_any_work(port, headers, monkeypatch):
    started = []
    monkeypatch.setattr(server, "run_generate", lambda *a: started.append(a))
    status, body = call(port, "POST", "/api/generate", headers, json.dumps({"prompt": "x"}).encode())
    assert status == 403 and "error" in body
    assert started == []


def test_rebound_host_cannot_read_the_api(port):
    status, _ = call(port, "GET", "/api/projects", {"Host": "evil.example"})
    assert status == 403
