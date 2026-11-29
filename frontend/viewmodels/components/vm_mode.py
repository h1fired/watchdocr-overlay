from frontend.viewmodels.common.mvvm import QmlViewModel
from qt.core import Property, Signal, QRect
from src.watchdocr.api.workflow import WorkflowAPI
from src.watchdocr.mode import ModeSession, Mode, Feature
from config import settings
from qasync import asyncSlot


class ModeViewModel(QmlViewModel):
    _name = 'Mode'
    _needed_api = (WorkflowAPI,)

    changed = Signal()

    def onLoaded(self):
        self._session = ModeSession(
            self.getApi(WorkflowAPI),
            settings,
            on_change=self.changed.emit
        )

    @Property(str, notify=changed)
    def mode(self) -> str:
        return self._session.mode.value

    @Property(bool, notify=changed)
    def paused(self) -> bool:
        return self._session.paused

    @Property(bool, notify=changed)
    def active(self) -> bool:
        return self._session.active

    @Property('QVariantMap', notify=changed)
    def unavailable(self) -> dict:
        """Feature -> reason why it's unavailable, empty when available."""
        return {
            feature.value: self._session.unavailable_reason(feature)
            for feature in Feature
        }

    @asyncSlot(str)
    async def setMode(self, mode: str):
        await self._session.set_mode(Mode(mode))

    @asyncSlot()
    async def startSelection(self):
        await self._session.start_selection()

    @asyncSlot(QRect)
    async def releaseSelection(self, box: QRect):
        boundings = None
        if not box.isEmpty():
            boundings = (box.x(), box.y(), box.width(), box.height())
        await self._session.release_selection(boundings)

    @asyncSlot()
    async def togglePause(self):
        await self._session.toggle_pause()
