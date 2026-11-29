from src.watchdocr.api.workflow import WorkflowAPI
from src.watchdocr.workflow import WatchdOcrWorkflow
from src.watchdocr.workflow.workflows import OnetimeWorkflow, LiveWorkflow
from enum import StrEnum
from typing import Any, Callable
import asyncio


class Mode(StrEnum):
    ONETIME = 'onetime'
    LIVE = 'live'


class Feature(StrEnum):
    SCREENS_PREVIEW = 'screens_preview'
    TEXT_CONSOLE = 'text_console'
    VISUAL_HINTS = 'visual_hints'
    TEXT_VIEWER = 'text_viewer'
    PAUSE = 'pause'


Boundings = tuple[int, int, int, int]


MODE_TITLES: dict[Mode, str] = {
    Mode.ONETIME: 'One-time',
    Mode.LIVE: 'Live',
}

MODE_WORKFLOWS: dict[Mode, type[WatchdOcrWorkflow]] = {
    Mode.ONETIME: OnetimeWorkflow,
    Mode.LIVE: LiveWorkflow,
}

FEATURE_MODES: dict[Feature, frozenset[Mode]] = {
    Feature.SCREENS_PREVIEW: frozenset({Mode.ONETIME}),
    Feature.TEXT_CONSOLE: frozenset({Mode.ONETIME}),
    Feature.VISUAL_HINTS: frozenset({Mode.ONETIME}),
    Feature.TEXT_VIEWER: frozenset({Mode.LIVE}),
    Feature.PAUSE: frozenset({Mode.LIVE}),
}


class ModeSession:
    def __init__(
        self,
        workflows: WorkflowAPI,
        settings: Any,
        on_change: Callable[[], None] | None = None
    ):
        self._workflows = workflows
        self._settings = settings
        self._on_change = on_change
        self._lock = asyncio.Lock()  # Keeps requested order of changes

        self._mode = Mode.ONETIME
        self._paused = False
        self._has_area = False
        self._selecting = False

    @property
    def mode(self) -> Mode:
        return self._mode

    @property
    def paused(self) -> bool:
        return self._paused

    @property
    def active(self) -> bool:
        return self._workflows.is_active()

    def unavailable_reason(self, feature: Feature) -> str:
        if self._mode not in FEATURE_MODES[feature]:
            return f'Not available in {MODE_TITLES[self._mode]} mode'
        if feature is Feature.PAUSE and not self._has_area:
            return 'Select an area first'
        return ''

    async def set_mode(self, mode: Mode):
        async with self._lock:
            if mode is self._mode:
                return

            self._mode = mode
            self._paused = False
            await self._workflows.switch_to(MODE_WORKFLOWS[mode])
            await self._apply_running()

            if mode is Mode.LIVE:
                # Text viewer is the only output of Live mode
                self._settings.text_viewer_show = True
        self._notify()

    async def start_selection(self):
        async with self._lock:
            self._selecting = True
            # Live mode must not recognize the area that is being changed
            await self._apply_running()
        self._notify()

    async def release_selection(self, boundings: Boundings | None):
        async with self._lock:
            self._selecting = False
            self._has_area = boundings is not None

            if self._has_area:
                # New area means user wants to see it recognized
                self._paused = False
                # Context goes first, so started workflow never sees old area
                self._workflows.provide_context_data({'boundings': boundings})

            await self._apply_running()

            if self._has_area:
                self._workflows.execute()
        self._notify()

    async def toggle_pause(self):
        async with self._lock:
            if self.unavailable_reason(Feature.PAUSE):
                return

            self._paused = not self._paused
            await self._apply_running()
        self._notify()

    async def _apply_running(self):
        running = (
            self._has_area and not self._paused and
            not (self._mode is Mode.LIVE and self._selecting)
        )
        if running:
            await self._workflows.start()
        else:
            await self._workflows.stop()

    def _notify(self):
        if self._on_change is not None:
            self._on_change()
