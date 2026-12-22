# /// script
# requires-python = ">=3.11"
# dependencies = ["aiohttp"]
# ///
# Three fake phones play the real game through the real tunnel:  uv run phones/test.py <path to Godot>
import asyncio, json, os, pathlib, re, sys, time
import aiohttp

HERE = pathlib.Path(__file__).parent
log, bad = [""], 0


def check(what, ok):
    global bad
    bad += not ok
    print("ok   " if ok else "WRONG", what, flush=True)


async def until(test, seconds=10.0):
    end = time.monotonic() + seconds
    while time.monotonic() < end:
        if test(): return True
        await asyncio.sleep(0.03)
    return False


def now(pattern): return re.search(pattern, log[-1])


class Phone:
    def __init__(self, web, url, id_): self.web, self.url, self.id, self.heard = web, url, id_, []

    async def join(self):
        self.ws = await self.web.ws_connect(self.url + "/pad?id=" + self.id)
        self.task = asyncio.create_task(self.listen())

    async def listen(self):
        async for m in self.ws: self.heard.append((time.monotonic(), json.loads(m.data)))

    def got(self, key): return any(key in m for _, m in self.heard)

    async def press(self, *buttons):
        for b in buttons: await self.ws.send_str(b)


async def main():
    process = await asyncio.create_subprocess_exec("uv", "run", "-q", str(HERE / "server.py"), sys.argv[1], "--headless", "-s", "res://tests/phones.gd", stdout=asyncio.subprocess.PIPE, stderr=asyncio.subprocess.STDOUT, env=os.environ | {"CHOCO_PORT": "8138"})
    link = []

    async def read():
        async for raw in process.stdout:
            text = raw.decode(errors="replace").strip()
            if text.startswith("STATE"): log.append(text)
            elif text.startswith("PHONES:"): link.append(text.split()[1])
            elif "ERROR" in text or "Error" in text: print("   ", text)
    reader = asyncio.create_task(read())
    begin = time.monotonic()
    check("tunnel opens", await until(lambda: link, 40))
    print(f"      after {time.monotonic() - begin:.0f} s: {link[0]}")
    async with aiohttp.ClientSession() as web:
        for _ in range(30):  # A new address takes a few seconds until the internet knows it.
            try:
                async with web.get(link[0]) as answer:
                    if answer.status == 200: break
            except aiohttp.ClientError: pass
            await asyncio.sleep(1)
        print(f"      page reachable after {time.monotonic() - begin:.0f} s")
        async with web.get(link[0] + "/game", headers={"Upgrade": "websocket"}) as answer: check(f"nobody outside can pose as the game ({answer.status})", answer.status in (403, 400))
        a, b, c = (Phone(web, link[0], x) for x in "abc")
        await a.join(); check("first phone is mihi", await until(lambda: a.got("seat") and now("here=10")))
        await b.join(); check("second phone is Meghana, the match gets picked", await until(lambda: now("STATE title mode=pvp here=11")))
        await c.join(); check("third phone waits in line", await until(lambda: c.got("wait")))
        await c.press("U", "D"); await a.press("U")
        await asyncio.sleep(0.5); check("one jump does not start it", bool(now("STATE title")))
        await a.press("leave"); check("leaving takes READY back, the next in line gets the seat", await until(lambda: c.got("seat")))
        await b.press("U"); await asyncio.sleep(1.5); check("so one jump still does not start it", bool(now("STATE title")))
        await c.press("leave"); c.heard.clear(); await until(lambda: now("here=01")); await a.join(); await until(lambda: now("here=11")); await c.join(); await a.press("U"); check("both jump: tutorial with two dummies", await until(lambda: now("STATE lesson .*dummy=11")))
        check("tutorial ends, real fighters are back, fight starts", await until(lambda: now("STATE fight .*dummy=00"), 40))
        await a.press("R1"); check("only mihi walks", await until(lambda: now(r"mihi=free:100 x-?[01] meghana=free:100 x3")))
        await a.press("R0"); await b.press("L1"); await until(lambda: now(r"x[01] w")); await b.press("L0")
        for _ in range(9): await asyncio.gather(a.press("D"), b.press("R1") if _ == 4 else a.press("bogus")); await asyncio.sleep(0.11)
        await b.press("R0"); check("mihi's phone hits", await until(lambda: now(r"meghana=\w+:(?!100)\d+")))
        check("Meghana's phone buzzes", await until(lambda: b.got("buzz")))
        a.heard.clear(); times = []
        for _ in range(12):
            t = time.monotonic(); await a.press("ping"); await until(lambda: a.heard and "pong" in a.heard[-1][1] and a.heard[-1][0] >= t); times.append(a.heard[-1][0] - t); await asyncio.sleep(0.05)
        times.sort(); print(f"      there and back: middle {times[6]*1000:.0f} ms, slowest {times[-1]*1000:.0f} ms")
        await a.press("L1"); await asyncio.sleep(0.4); a.task.cancel(); await a.ws.close()
        check("lost phone: seat empty", await until(lambda: now("here=01")))
        x = re.search(r"mihi=\w+:\d+ x(-?\d+)", log[-1])[1]; await asyncio.sleep(0.6)
        check("and mihi stops walking", abs(int(re.search(r"mihi=\w+:\d+ x(-?\d+)", log[-1])[1]) - int(x)) <= 1)
        await a.join(); check("back within 8 s: same fighter again", await until(lambda: now("here=11")) and not c.got("seat"))
        await b.press("leave"); check("LEAVE gives the seat to the next in line", await until(lambda: c.got("seat"), 5))
        await asyncio.gather(*(p.ws.close() for p in (a, c)))
        check("everybody gone: back to the menu", await until(lambda: now("STATE menu"), 35))
    os.system(f"taskkill /F /T /PID {process.pid} > NUL") if os.name == "nt" else process.terminate()
    reader.cancel()
    print("wrong:", bad)

asyncio.run(main())
