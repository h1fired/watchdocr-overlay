from frontend.viewmodels.common.mvvm import QmlViewModel
from qt.core import Signal, Property
from src.common.event import IEvent, EventData
from src.watchdocr.api.processor import ProcessorAPI
from src.watchdocr.api.workflow import WorkflowAPI
from src.watchdocr.processor.processor import Events
import json


class ProcessorViewModel(QmlViewModel):
    _name = 'Processor'
    _needed_api = (ProcessorAPI, WorkflowAPI)

    resultReceived = Signal(str)
    recognizerStatusChanged = Signal()

    def onLoaded(self):
        self._api = self.getApi(ProcessorAPI)
        self._workflow_api = self.getApi(WorkflowAPI)
        self.getEventSystem().listen(self.onEvent)

        self._recognizer_status = 0

    def onEvent(self, event: IEvent, data: EventData):
        match event:
            case Events.PROCESSOR_RESULT_RECEIVED:
                if self._workflow_api.is_active():
                    self.resultReceived.emit(json.dumps(data.data))
            case Events.PROCESSOR_STATUS_CHANGED:
                self._recognizer_status = data.status
                self.recognizerStatusChanged.emit()

    def getRecognizerStatus(self):
        return self._recognizer_status

    recognizerStatus = Property(int, getRecognizerStatus, notify=recognizerStatusChanged)
