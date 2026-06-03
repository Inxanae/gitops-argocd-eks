# Sample microservice - Author: Vignesh V
from http.server import HTTPServer, BaseHTTPRequestHandler
import json, os

class Handler(BaseHTTPRequestHandler):
    def log_message(self, format, *args): pass  # suppress request logs
    def do_GET(self):
        if self.path == "/health":
            body = json.dumps({"status": "healthy"}).encode()
        else:
            body = json.dumps({
                "message": "GitOps EKS Demo by Vignesh V",
                "env": os.getenv("APP_ENV", "dev"),
                "version": os.getenv("APP_VERSION", "1.0.0")
            }).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(body)

if __name__ == "__main__":
    server = HTTPServer(("0.0.0.0", 8080), Handler)
    print("Server running on :8080")
    server.serve_forever()
