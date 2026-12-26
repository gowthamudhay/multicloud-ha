import json
import threading
import unittest
import urllib.request
from http.server import ThreadingHTTPServer

from app import Handler


class AppTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.server = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
        threading.Thread(target=cls.server.serve_forever, daemon=True).start()
        cls.url = f"http://127.0.0.1:{cls.server.server_port}"

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        cls.server.server_close()

    def get(self, path):
        with urllib.request.urlopen(self.url + path) as r:
            return json.load(r)

    def test_health(self):
        self.assertEqual(self.get("/health")["status"], "healthy")

    def test_root(self):
        self.assertIn("cloud", self.get("/"))


if __name__ == "__main__":
    unittest.main()
