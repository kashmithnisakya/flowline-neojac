"""The sandbox's proxy: what it lets through, and what it refuses. Run: python3 -m unittest discover bridge"""

import asyncio
import contextlib
import io
import unittest

from egress import Egress, Refused, is_public, one_request, split_address, wanted

NAMES = {
    "flowline.test": ["127.0.0.1"],
    "public.test": ["93.184.216.34"],
    "inside.test": ["10.0.0.7", "::ffff:169.254.169.254"],
}


class Rig(Egress):
    """The proxy with its names made up, and a note of what it would have connected to."""

    async def look_up(self, host, port):
        if host not in NAMES:
            raise OSError(host)
        return NAMES[host]


class Reading(unittest.TestCase):
    def test_addresses(self):
        self.assertEqual(split_address("GitHub.com:443"), ("github.com", 443))
        self.assertEqual(split_address("github.com.:443"), ("github.com", 443))
        for bad in ["github.com", "a@github.com:443", "github.com:443/x", ":443", "github.com:x", ""]:
            with self.assertRaises(ValueError, msg=bad):
                split_address(bad)

    def test_request_lines(self):
        self.assertEqual(wanted(b"CONNECT a.test:443 HTTP/1.1"), ("a.test", 443, b""))
        self.assertEqual(
            wanted(b"POST http://a.test:81/x?y=1 HTTP/1.1"), ("a.test", 81, b"POST /x?y=1 HTTP/1.1")
        )
        for bad in [
            b"GET / HTTP/1.1",
            b"GET https://a.test/ HTTP/1.1",
            b"GET http://u:p@a.test/ HTTP/1.1",
            b"CONNECT a.test HTTP/1.1",
            b"nonsense",
            b"CONNECT \xff:443 HTTP/1.1",
        ]:
            with self.assertRaises(Refused, msg=bad):
                wanted(bad)

    def test_public(self):
        for ip in ["93.184.216.34", "2606:4700::1111"]:
            self.assertTrue(is_public(ip), ip)
        for ip in ["127.0.0.1", "10.1.2.3", "192.168.0.1", "172.17.0.1", "169.254.169.254", "::1",
                   "fe80::1%eth0", "fd00::1", "::ffff:10.0.0.1", "0.0.0.0", "100.64.0.1"]:
            self.assertFalse(is_public(ip), ip)

    def test_one_request(self):
        sent = one_request(b"Host: a\r\nProxy-Authorization: x\r\nConnection: keep-alive\r\n\r\n")
        self.assertEqual(sent, b"Host: a\r\nConnection: close\r\n\r\n")


class Through(unittest.IsolatedAsyncioTestCase):
    async def asyncSetUp(self):
        self.seen = []

        async def answer(reader, writer):
            self.seen.append(await reader.readuntil(b"\r\n\r\n"))
            writer.write(b"HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nhi")
            await writer.drain()
            writer.close()

        self.site = await asyncio.start_server(answer, "127.0.0.1", 0)
        self.port = self.site.sockets[0].getsockname()[1]
        rig = Rig(f"flowline.test:{self.port}", ["public.test:443", "inside.test:443", "gone.test:443"])
        self.proxy = await asyncio.start_server(rig.serve, "127.0.0.1", 0)

    async def asyncTearDown(self):
        self.proxy.close()
        self.site.close()

    async def say(self, text: str) -> str:
        with contextlib.redirect_stdout(io.StringIO()):
            reader, writer = await asyncio.open_connection(*self.proxy.sockets[0].getsockname())
            writer.write(text.encode())
            got = await asyncio.wait_for(reader.read(), 5)
            writer.close()
        return got.decode()

    async def test_flowline_may_be_private(self):
        got = await self.say(f"GET http://flowline.test:{self.port}/x HTTP/1.1\r\nHost: f\r\n\r\n")
        self.assertTrue(got.endswith("hi"), got)
        self.assertEqual(self.seen, [b"GET /x HTTP/1.1\r\nHost: f\r\nConnection: close\r\n\r\n"])

    async def test_a_tunnel(self):
        got = await self.say(f"CONNECT flowline.test:{self.port} HTTP/1.1\r\n\r\nGET /y HTTP/1.1\r\n\r\n")
        self.assertIn("200 Connection Established", got)
        self.assertTrue(got.endswith("hi"), got)

    async def test_refusals(self):
        for asked, status in [
            ("other.test:443", "403"),
            ("public.test:80", "403"),
            ("127.0.0.1:%d" % self.port, "403"),
            ("inside.test:443", "403"),
            ("gone.test:443", "502"),
            ("nonsense", "400"),
        ]:
            got = await self.say(f"CONNECT {asked} HTTP/1.1\r\n\r\n")
            self.assertTrue(got.startswith(f"HTTP/1.1 {status} "), (asked, got))
        self.assertEqual(self.seen, [])


if __name__ == "__main__":
    unittest.main()
