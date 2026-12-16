#!/usr/bin/python3
"""Keep Owly running during a desktop session and ask about every offer."""
import asyncio
import json
import signal
import unicodedata
from pathlib import Path

INBOX = Path.home() / "Downloads" / "AirDrop"
PIPE = asyncio.subprocess.PIPE


def label(value, limit=110):
    clean = ''.join(ch if ch.isprintable() and unicodedata.category(ch) != 'Cf' else ' '
                    for ch in value)
    if len(clean) > limit:
        clean = clean[:limit-21] + '…' + clean[-20:]
    return clean.replace('<', '‹').replace('>', '›').replace('&', '＆')


async def stop(child):
    if child.returncode is None:
        try:
            child.terminate()
            await asyncio.wait_for(child.wait(), 5)
        except TimeoutError:
            child.kill()
            await child.wait()
        except ProcessLookupError:
            pass


async def ask(offer, writer):
    accepted = False
    try:
        items = offer['items']
        preview = '\n'.join(label(s) for s in items[:3])
        if len(items) > 3:
            preview += f"\nand {len(items)-3} more"
        message = f"Accept from {label(offer['sender'], 60)}?\n\n{preview}"
        prompt = await asyncio.create_subprocess_exec(
            '/usr/bin/hyprland-dialog', '--title', 'AirDrop', '--apptitle', 'AirDrop',
            '--text', message, '--buttons', 'Decline;Accept', stdout=PIPE)
        try:
            output, _ = await asyncio.wait_for(prompt.communicate(), offer['timeout'])
            accepted = output.strip() == b'Accept'
        finally:
            await stop(prompt)
    except (TimeoutError, OSError):
        pass
    writer.write((json.dumps({'id': offer['id'], 'accept': accepted}) + '\n').encode())
    await writer.drain()


async def receive(process):
    pending = {}
    try:
        async for line in process.stdout:
            event = json.loads(line)
            kind, ident = event['event'], event.get('id')
            if kind == 'request':
                if any(not t.done() for t in pending.values()):
                    process.stdin.write((json.dumps({'id': ident, 'accept': False})+'\n').encode())
                    await process.stdin.drain()
                else:
                    pending[ident] = asyncio.create_task(ask(event, process.stdin))
                continue
            task = pending.pop(ident, None)
            if task and not task.done():
                task.cancel()
            if kind == 'received':
                notice = f"Saved {len(event['paths'])} item(s) in Downloads/AirDrop"
            elif kind == 'urls':
                notice = '\n'.join(label(s, 300) for s in event['urls'][:3])
            elif kind == 'failed':
                notice = "Transfer failed. Try opening AirDrop again."
            else:
                continue
            notify = await asyncio.create_subprocess_exec(
                '/usr/bin/notify-send', '-a', 'AirDrop', '--', 'AirDrop', notice)
            await notify.wait()
    finally:
        for task in pending.values():
            task.cancel()


async def start(*args):
    proc = await asyncio.create_subprocess_exec('/usr/bin/owly', *args, '--json',
                                                stdin=PIPE, stdout=PIPE, limit=2**20)
    try:
        line = await asyncio.wait_for(proc.stdout.readline(), 30)
        if not line or json.loads(line)['event'] != 'ready':
            raise RuntimeError(f'Owly {args[0]} did not become ready')
    except BaseException:
        await stop(proc)
        raise
    return proc


async def main():
    loop = asyncio.get_running_loop()
    halt = asyncio.Event()
    loop.add_signal_handler(signal.SIGTERM, halt.set)
    INBOX.mkdir(mode=0o700, parents=True, exist_ok=True)
    # Never interrupt a regular Wi-Fi connection on login or restart.
    while Path('/sys/class/net/wlp4s0/operstate').read_text().strip() == 'up':
        try:
            await asyncio.wait_for(halt.wait(), 15)
            return
        except TimeoutError:
            pass
    radio = await start('radio', 'up')
    try:
        receiver = await start('receive', '--dir', str(INBOX))
        try:
            print('AirDrop receiver ready', flush=True)
            tasks = [asyncio.create_task(coro) for coro in
                     (halt.wait(), radio.wait(), receive(receiver))]
            done, waiting = await asyncio.wait(tasks, return_when=asyncio.FIRST_COMPLETED)
            for task in waiting:
                task.cancel()
            await asyncio.gather(*waiting, return_exceptions=True)
            for task in done:
                task.result()
            if not halt.is_set():
                raise RuntimeError('AirDrop session ended unexpectedly')
        finally:
            await stop(receiver)
    finally:
        await stop(radio)


if __name__ == '__main__':
    asyncio.run(main())
