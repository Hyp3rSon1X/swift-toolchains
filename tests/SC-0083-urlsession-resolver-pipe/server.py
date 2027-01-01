# Local HTTP server. Usage: server.py <port>. Every GET gets "hello\n"; the connection stays open.
import http.server, sys


class Handler(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Length", "6")
        self.end_headers()
        self.wfile.write(b"hello\n")

    def log_message(self, *args):
        pass


class Server(http.server.ThreadingHTTPServer):
    request_queue_size = 512

    def handle_error(self, request, client_address):
        pass  # cancelled clients


Server(("127.0.0.1", int(sys.argv[1])), Handler).serve_forever()
