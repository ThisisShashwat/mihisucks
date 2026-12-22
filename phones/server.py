# /// script
# requires-python = ">=3.11"
# dependencies = ["aiohttp", "segno"]
# ///
# Phones as controllers. Start everything with:  uv run phones/server.py <path to Godot>
# It serves the controller page, opens a Cloudflare quick tunnel to it, starts the game and passes the buttons on.
# Every phone gets one fighter and can only press that fighter's buttons. Everybody else waits in line.
import asyncio, json, os, pathlib, re, shutil, sys, time
import segno
from aiohttp import web

HERE = pathlib.Path(__file__).parent
PORT = int(os.environ.get("CHOCO_PORT", 8137))
CLOUDFLARED = shutil.which("cloudflared") or r"C:\Program Files (x86)\cloudflared\cloudflared.exe"
BUTTONS = {"L1", "L0", "R1", "R0", "U", "D"}
KEEP = 8.0  # Seconds a seat stays reserved after the connection drops.
IDLE = 40.0  # Without any press for this long, somebody waiting gets the seat.


class Seat:
    def __init__(self): self.id, self.ws, self.gone, self.pressed = "", None, 0.0, 0.0
    def free(self): return not self.id or (self.ws is None and time.monotonic() - self.gone > KEEP)


seats, line, game, link = [Seat(), Seat()], [], None, ""


async def tell(ws, **message):
    if ws is not None and not ws.closed:
        try: await ws.send_str(json.dumps(message))
        except ConnectionError: pass


async def tell_game(**message): await tell(game, **message)


async def news():
    await tell_game(players=[s.ws is not None for s in seats], waiting=len(line))
    for place, (_, ws) in enumerate(line): await tell(ws, wait=place + 1)


async def sit(i, id_, ws):
    old, seat = seats[i].ws, seats[i]
    seat.id, seat.ws, seat.pressed = id_, ws, time.monotonic()
    if old is not None and old is not ws: await old.close()
    await tell(ws, seat=i)


async def stand(i):
    seats[i].ws, seats[i].gone = None, time.monotonic()
    for button in ("L0", "R0"): await tell_game(seat=i, button=button)


async def place(id_, ws):
    mine = [i for i, s in enumerate(seats) if s.id == id_] or ([i for i, s in enumerate(seats) if s.free()] if not line else [])
    if mine: await sit(mine[0], id_, ws)
    else: line.append((id_, ws))
    await news()


async def usher():  # The next one in line gets a seat as soon as one is free.
    while True:
        await asyncio.sleep(1)
        for i, seat in enumerate(seats):
            if line and (seat.free() or time.monotonic() - seat.pressed > IDLE):
                if seat.ws is not None:
                    await tell(seat.ws, bye=1)
                    await stand(i)
                await sit(i, *line.pop(0))
                await news()


async def pad(request):
    ws = web.WebSocketResponse(heartbeat=5, max_msg_size=64)
    await ws.prepare(request)
    await place(request.query.get("id", "")[:40] or os.urandom(8).hex(), ws)
    async for message in ws:
        i = next((i for i, s in enumerate(seats) if s.ws is ws), None)
        if message.data == "leave":
            break
        if message.data == "ping": await ws.send_str('{"pong":1}')
        elif i is not None and message.data in BUTTONS:
            seats[i].pressed = time.monotonic()
            await tell_game(seat=i, button=message.data)
    mine = [i for i, s in enumerate(seats) if s.ws is ws]
    for i in mine:
        await stand(i)
        if ws.close_code is None: seats[i].id = ""  # Pressed LEAVE: the seat is free at once.
    line[:] = [entry for entry in line if entry[1] is not ws]
    await news()
    if not ws.closed: await ws.close()
    return ws


async def play(request):  # The game itself, only from this computer.
    global game
    if request.headers.get("Cf-Connecting-Ip") or request.remote not in ("127.0.0.1", "::1"):
        raise web.HTTPForbidden()
    ws = web.WebSocketResponse()
    await ws.prepare(request)
    game = ws
    await show_link()
    await news()
    async for message in ws:
        order = json.loads(message.data)
        await tell(seats[order["seat"]].ws, **order["say"])
    game = None
    return ws


async def show_link():
    rows = ["".join("1" if dot else "0" for dot in row) for row in segno.make(link, error="m", micro=False).matrix] if link else []
    await tell_game(link=link, qr=rows)


async def tunnel():
    global link
    while True:
        process = await asyncio.create_subprocess_exec(CLOUDFLARED, "tunnel", "--no-autoupdate", "--url", f"http://127.0.0.1:{PORT}", stdout=asyncio.subprocess.DEVNULL, stderr=asyncio.subprocess.PIPE)
        found = ""
        try:
            async for raw in process.stderr:
                text = raw.decode(errors="replace")
                found = (re.search(r"https://[-a-z0-9]+\.trycloudflare\.com", text) or [found])[0]
                if found and not link and "Registered tunnel connection" in text:
                    link = found
                    print("PHONES:", link, flush=True)
                    await show_link()
        finally:
            if process.returncode is None: process.kill()
        link = ""
        await show_link()
        await asyncio.sleep(2)


async def main():
    app = web.Application()
    page = lambda _: web.FileResponse(HERE / "pad.html", headers={"Cache-Control": "no-store"})
    app.add_routes([web.get("/", page), web.get("/pad", pad), web.get("/game", play)])
    runner = web.AppRunner(app)
    await runner.setup()
    await web.TCPSite(runner, "127.0.0.1", PORT).start()
    jobs = [asyncio.create_task(usher()), asyncio.create_task(tunnel())]
    if len(sys.argv) > 1:
        env = os.environ | {"CHOCO_PHONES": str(PORT)}
        while True:
            process = await asyncio.create_subprocess_exec(sys.argv[1], "--path", str(HERE.parent), *sys.argv[2:], env=env)
            if await process.wait() != 7: break  # F5 in the game: start it again, same link, same phones.
    else: await asyncio.Event().wait()
    for job in jobs: job.cancel()
    await asyncio.gather(*jobs, return_exceptions=True)
    await runner.cleanup()


if __name__ == "__main__": asyncio.run(main())
