from src.watchdocr.api.workflow import WorkflowAPI
from src.watchdocr.mode import ModeSession, Mode, Feature
from src.watchdocr.processor.processor import PipelineStrategy
from src.watchdocr.workflow import WatchdOcrWorkflowManager
from src.watchdocr.workflow.live import LiveWorkflow
from src.watchdocr.workflow.onetime import OnetimeWorkflow
from tests.test_workflow import FakeProcessor
from types import SimpleNamespace
import pytest


AREA = (10, 20, 300, 100)
OTHER_AREA = (50, 60, 200, 80)


@pytest.fixture
async def env():
    processor = FakeProcessor(boundings=(0, 0, 0, 0))
    manager = WatchdOcrWorkflowManager(
        workflows=(OnetimeWorkflow(processor), LiveWorkflow(processor))
    )
    await manager.switch_to(OnetimeWorkflow)  # Like the app on start

    workflows = WorkflowAPI.__new__(WorkflowAPI)  # Skips kernel lookup
    workflows._manager = manager

    changes = []
    settings = SimpleNamespace(text_viewer_show=False)
    session = ModeSession(workflows, settings, on_change=lambda: changes.append(1))

    yield SimpleNamespace(
        session=session, processor=processor, settings=settings, changes=changes
    )
    await manager.stop()


async def test_features_are_available_only_in_their_mode(env):
    session = env.session

    assert session.unavailable_reason(Feature.SCREENS_PREVIEW) == ''
    assert session.unavailable_reason(Feature.VISUAL_HINTS) == ''
    assert session.unavailable_reason(Feature.TEXT_VIEWER) == 'Not available in One-time mode'
    assert session.unavailable_reason(Feature.PAUSE) == 'Not available in One-time mode'

    await session.set_mode(Mode.LIVE)

    assert session.unavailable_reason(Feature.TEXT_VIEWER) == ''
    assert session.unavailable_reason(Feature.TEXT_CONSOLE) == 'Not available in Live mode'
    assert session.unavailable_reason(Feature.SCREENS_PREVIEW) == 'Not available in Live mode'
    assert session.unavailable_reason(Feature.PAUSE) == 'Select an area first'

    await session.release_selection(AREA)

    assert session.unavailable_reason(Feature.PAUSE) == ''


async def test_live_mode_recognizes_area_only_after_release(env):
    session = env.session
    await session.set_mode(Mode.LIVE)

    await session.start_selection()
    assert not session.active

    await session.release_selection(AREA)
    assert session.active
    assert env.processor.config().boundings == AREA

    # Changing existing area stops recognition of the old one
    await session.start_selection()
    assert not session.active

    await session.release_selection(OTHER_AREA)
    assert session.active
    assert env.processor.config().boundings == OTHER_AREA


async def test_onetime_mode_recognizes_released_area(env):
    session = env.session

    await session.release_selection(AREA)

    assert session.active
    assert env.processor.config().boundings == AREA
    assert PipelineStrategy.OCR_TRANSLATION in env.processor.strategies

    # Workflow stays ready while user selects the next area
    await session.start_selection()
    assert session.active


async def test_cleared_area_stops_recognition(env):
    session = env.session
    await session.set_mode(Mode.LIVE)
    await session.release_selection(AREA)

    await session.release_selection(None)

    assert not session.active
    assert session.unavailable_reason(Feature.PAUSE) == 'Select an area first'


async def test_pause_stops_live_recognition_and_new_area_resumes_it(env):
    session = env.session
    await session.set_mode(Mode.LIVE)
    await session.release_selection(AREA)

    await session.toggle_pause()
    assert session.paused
    assert not session.active

    await session.toggle_pause()
    assert not session.paused
    assert session.active

    await session.toggle_pause()
    await session.release_selection(OTHER_AREA)
    assert not session.paused
    assert session.active


async def test_pause_is_ignored_when_unavailable(env):
    session = env.session

    await session.release_selection(AREA)
    await session.toggle_pause()  # One-time mode
    assert not session.paused

    await session.release_selection(None)
    await session.set_mode(Mode.LIVE)
    await session.toggle_pause()  # No area
    assert not session.paused


async def test_entering_live_mode_shows_text_viewer_and_resumes(env):
    session = env.session
    await session.set_mode(Mode.LIVE)
    assert env.settings.text_viewer_show is True

    await session.release_selection(AREA)
    await session.toggle_pause()
    env.settings.text_viewer_show = False

    await session.set_mode(Mode.ONETIME)
    assert env.settings.text_viewer_show is False

    await session.set_mode(Mode.LIVE)
    assert env.settings.text_viewer_show is True
    assert not session.paused
    assert session.active


async def test_every_change_is_reported(env):
    session = env.session

    await session.set_mode(Mode.LIVE)
    await session.start_selection()
    await session.release_selection(AREA)
    await session.toggle_pause()

    assert len(env.changes) == 4
