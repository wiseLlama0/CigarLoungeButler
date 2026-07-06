"""Shared process-lifecycle state (graceful-shutdown drain).

This lives in utils rather than bot.py because cogs cannot safely
`import bot`: the entrypoint runs as `__main__`, so `import bot` from a cog
creates a *second* module instance with its own globals, and state written
to one copy is invisible to the other. Both bot.py and the cogs import this
module instead, so they share one counter.

The aiohttp app lives here for the same reason: cogs that register webhook
routes (cogs/kofi.py) must attach them to the SAME app instance the
healthcheck server actually serves, not a phantom copy from `import bot`.
Routes must be registered before bot.py starts the server — aiohttp freezes
the router at AppRunner.setup() — so bot.py loads all extensions first.
"""
from aiohttp import web

web_app = web.Application()

_shutting_down = False
_active_submissions = 0


def begin_shutdown():
    global _shutting_down
    _shutting_down = True


def is_shutting_down() -> bool:
    return _shutting_down


def submission_start():
    global _active_submissions
    _active_submissions += 1


def submission_end():
    global _active_submissions
    _active_submissions = max(0, _active_submissions - 1)


def active_submissions() -> int:
    return _active_submissions
