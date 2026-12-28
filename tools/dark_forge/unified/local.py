from http.server import BaseHTTPRequestHandler, HTTPServer
from core import HERE
import json

def serve(studio):
    class Handler(BaseHTTPRequestHandler):
        def log_message(self,*args): pass
        def send(self,mime,body):
            self.send_response(200)
            self.send_header('Content-Type',mime+'; charset=utf-8')
            self.send_header('Cache-Control','no-store')
            self.send_header('Content-Security-Policy',"default-src 'none'; frame-ancestors 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; connect-src 'self'; img-src data:")
            self.end_headers()
            self.wfile.write(body)
        def do_GET(self):
            if self.path!='/' or self.headers.get('Host')!='127.0.0.1:8718':
                return self.send_error(403)
            self.send('text/html',(HERE/'index.html').read_bytes())
        def do_POST(self):
            if (self.path!='/read' or self.headers.get('Host')!='127.0.0.1:8718'
                or self.headers.get('Origin')!='http://127.0.0.1:8718'
                or self.headers.get('Content-Type')!='application/json'):
                return self.send_error(403)
            try:
                n=int(self.headers.get('Content-Length',0))
                if not 0<n<=4096: return self.send_error(413)
                action,q=json.loads(self.rfile.read(n))
                data=studio.execute(action,q)
            except Exception as exc:
                data={'error':str(exc)[:190]}
            self.send('application/json',json.dumps(data).encode())
    print('http://127.0.0.1:8718',flush=True)
    HTTPServer(('127.0.0.1',8718),Handler).serve_forever()
