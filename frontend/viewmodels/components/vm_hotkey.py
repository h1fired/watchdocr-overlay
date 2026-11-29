from frontend.viewmodels.common.mvvm import QmlViewModel
from frontend.utils import ghotkey
from qt.core import Signal, Slot
from typing import Callable


_ignore_flag = False
_bound_hotkeys: dict[Callable, str] = {}


def toggle_window_visibility():
    if _ignore_flag:
        return

    from frontend.core import GuiCoreApplication
    gui = GuiCoreApplication()
    system_obj = gui.system_obj()
    system_obj.requestVisibilitySwap()


def rebind_hotkey(hotkey: str, callback: Callable):
    # Each callback owns one hotkey, so changing it keeps the others bound
    previous = _bound_hotkeys.pop(callback, None)
    if previous:
        ghotkey.unbind(previous, callback)
    if hotkey:
        ghotkey.bind(hotkey, callback)
        _bound_hotkeys[callback] = hotkey


class HotkeyViewModel(QmlViewModel):
    _name = 'Hotkey'

    livePauseToggleRequested = Signal()

    @Slot(str)
    def changeOverlayToggleHotkey(self, hotkey: str):
        rebind_hotkey(hotkey, toggle_window_visibility)

    @Slot(str)
    def changeLivePauseHotkey(self, hotkey: str):
        rebind_hotkey(hotkey, self._requestLivePauseToggle)

    @Slot(bool)
    def blockHotkeys(self, value: bool):
        global _ignore_flag
        _ignore_flag = value

    def _requestLivePauseToggle(self):
        if _ignore_flag:
            return
        self.livePauseToggleRequested.emit()
