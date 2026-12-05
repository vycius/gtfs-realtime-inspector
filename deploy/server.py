#!/usr/bin/env python3
"""Serve the inspector and proxy public http(s) feeds from the same origin."""

import ipaddress
import os
import socket
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from urllib.error import HTTPError, URLError
from urllib.parse import parse_qs, urlparse
from urllib.request import HTTPRedirectHandler, Request, build_opener

MAX_BYTES = 80 * 1024 * 1024
TIMEOUT = 30


def public_host(hostname: str) -> bool:
    try:
        addresses = {item[4][0] for item in socket.getaddrinfo(hostname, None)}
    except socket.gaierror:
        return False
    if not addresses:
        return False
    for address in addresses:
        ip = ipaddress.ip_address(address)
        if (
            ip.is_private
            or ip.is_loopback
            or ip.is_link_local
            or ip.is_multicast
            or ip.is_reserved
            or ip.is_unspecified
        ):
            return False
    return True


class _Redirects(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        host = urlparse(newurl).hostname
        if host is None or not public_host(host):
            raise HTTPError(newurl, 403, "redirect is not allowed", headers, fp)
        return super().redirect_request(req, fp, code, msg, headers, newurl)


class Handler(SimpleHTTPRequestHandler):
    def do_GET(self):
        parsed = urlparse(self.path)
        if parsed.path == "/fetch":
            self._fetch(parsed.query)
            return
        relative = parsed.path.lstrip("/") or "index.html"
        local = os.path.abspath(os.path.join(os.getcwd(), relative))
        if not local.startswith(os.getcwd() + os.sep) and local != os.getcwd():
            self.send_error(404)
            return
        if not os.path.isfile(local):
            self.path = "/index.html"
        super().do_GET()

    def _fetch(self, query: str) -> None:
        raw = (parse_qs(query).get("url") or [None])[0]
        target = urlparse(raw) if raw else None
        if (
            target is None
            or target.scheme not in ("http", "https")
            or not target.hostname
            or target.username
            or target.password
            or not public_host(target.hostname)
        ):
            self.send_error(400, "that URL cannot be fetched")
            return
        opener = build_opener(_Redirects)
        request = Request(raw, headers={"User-Agent": "gtfs-realtime-inspector"})
        try:
            with opener.open(request, timeout=TIMEOUT) as response:
                body = response.read(MAX_BYTES + 1)
                if len(body) > MAX_BYTES:
                    self.send_error(413, "response is too large")
                    return
                content_type = response.headers.get("Content-Type", "application/octet-stream")
        except (HTTPError, URLError, TimeoutError, OSError):
            self.send_error(502, "the feed could not be fetched")
            return
        self.send_response(200)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)


def main() -> None:
    server = ThreadingHTTPServer(("0.0.0.0", 8080), Handler)
    server.serve_forever()


if __name__ == "__main__":
    main()
