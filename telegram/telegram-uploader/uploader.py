#!/usr/bin/env python3
import asyncio
import fcntl
import logging
import os
import shutil
import sys
from pathlib import Path

from telethon import TelegramClient

UPLOAD_DIR = Path(os.environ.get("UPLOAD_DIR", "/upload"))
UPLOADED_DIR = Path(os.environ.get("UPLOADED_DIR", "/upload/uploaded"))
SESSION_DIR = Path(os.environ.get("SESSION_DIR", "/data"))
SESSION_NAME = os.environ.get("SESSION_NAME", "telegram_uploader")
API_ID = int(os.environ.get("API_ID", "0"))
API_HASH = os.environ.get("API_HASH", "")
CHAT_ID = os.environ.get("CHAT_ID", "")
RETRY_ATTEMPTS = int(os.environ.get("RETRY_ATTEMPTS", "3"))

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(name)s: %(message)s",
)
log = logging.getLogger("telegram-uploader")


def resolve_chat(client: TelegramClient) -> int | str:
    raw = CHAT_ID.strip()
    if raw.startswith("@"):
        return raw
    try:
        return int(raw)
    except ValueError:
        return raw


async def upload_file(client: TelegramClient, file: Path) -> None:
    chat = resolve_chat(client)
    entity = await client.get_entity(chat)
    size = file.stat().st_size
    log.info("Uploading %s (%d bytes) to %s", file.name, size, entity.id)
    await client.send_file(entity, str(file), force_document=True, caption=file.name)
    log.info("Upload of %s finished", file.name)


async def main() -> None:
    if not API_ID or not API_HASH or not CHAT_ID:
        log.error("API_ID, API_HASH and CHAT_ID must be set")
        return

    UPLOAD_DIR.mkdir(parents=True, exist_ok=True)
    UPLOADED_DIR.mkdir(parents=True, exist_ok=True)
    SESSION_DIR.mkdir(parents=True, exist_ok=True)

    lock = open(SESSION_DIR / "uploader.lock", "w")
    try:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        log.info("Another uploader instance is already running, exiting")
        return

    files = sorted(UPLOAD_DIR.glob("*.zip"))
    if not files:
        log.info("No zip files found in %s", UPLOAD_DIR)
        return

    client = TelegramClient(SESSION_DIR / SESSION_NAME, API_ID, API_HASH)
    await client.start()
    log.info("Logged in as %s", (await client.get_me()).username)

    try:
        for file in files:
            if file.stat().st_size == 0:
                log.warning("Skipping %s: empty file", file.name)
                continue
            if not file.is_file():
                continue
            for attempt in range(1, RETRY_ATTEMPTS + 1):
                try:
                    await upload_file(client, file)
                    break
                except Exception:
                    log.exception("Attempt %d/%d failed for %s", attempt, RETRY_ATTEMPTS, file.name)
                    if attempt == RETRY_ATTEMPTS:
                        continue
            else:
                log.error("Giving up on %s after %d attempts", file.name, RETRY_ATTEMPTS)
                continue
            shutil.move(str(file), UPLOADED_DIR / file.name)
            log.info("Moved %s to %s", file.name, UPLOADED_DIR)
    finally:
        await client.disconnect()


if __name__ == "__main__":
    sys.exit(asyncio.run(main()))
