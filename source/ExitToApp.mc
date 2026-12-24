import Toybox.Application;
import Toybox.Communications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.PersistedContent;
import Toybox.System;
import Toybox.WatchUi;

const FIT_URL = "https://raw.githubusercontent.com/hab/garmin-exitto-workout/main/workout.fit";

class ExitToApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        var view = new MainView();
        return [view, new MainDelegate(view)];
    }
}

class MainView extends WatchUi.View {
    private var _text as String = "Press START";

    function initialize() {
        View.initialize();
    }

    function show(text as String) as Void {
        System.println(text);
        _text = text;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        dc.drawText(dc.getWidth() / 2, dc.getHeight() / 2, Graphics.FONT_SMALL, _text,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}

class MainDelegate extends WatchUi.BehaviorDelegate {
    private var _view as MainView;
    private var _busy as Boolean = false;

    function initialize(view as MainView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        if (_busy) { return true; }
        _busy = true;
        _view.show("Downloading...");
        Communications.makeWebRequest(FIT_URL, null, {
            :method => Communications.HTTP_REQUEST_METHOD_GET,
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_FIT
        }, method(:onDownloaded));
        return true;
    }

    function onDownloaded(code as Number, data as Dictionary or String or PersistedContent.Iterator or Null) as Void {
        _busy = false;
        var workout = data instanceof PersistedContent.Iterator ? data.next() : null;
        if (workout instanceof PersistedContent.Workout) {
            _view.show("Calling exitTo");
            System.exitTo(workout.toIntent());
        } else {
            _view.show("No workout, code " + code);
        }
    }
}
