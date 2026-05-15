import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
using Toybox.Time.Gregorian;
import Toybox.WatchUi;

class FlowFaceView extends WatchUi.WatchFace {
    var minutesOffset = 0;

    function initialize() {
        WatchFace.initialize();
        self.minutesOffset = (Gregorian.info(Time.now(), Time.FORMAT_SHORT).day * 1247771 + Gregorian.info(Time.now(), Time.FORMAT_SHORT).month*563) % 3 + 1;
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {
    }

    // Update the view
    function onUpdate(dc as Dc) as Void {
        // Get and show the current time
        var clockTime = System.getClockTime();
        var hour = clockTime.hour;
        var minute = (Math.floor((clockTime.min + minutesOffset) / 5 + 1) * 5);
        // var timeString = Lang.format("$1$:$2$", [hour.format("%02d"), minute.format("%02d")]);
        // var time_view = View.findDrawableById("TimeLabel") as Text;
        // time_view.setText(timeString);

        var today = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        var dateString = Lang.format(
            "$1$ $2$",
            [
                today.day_of_week,
                today.day,
                today.month,
            ]
        );
        var date_view = View.findDrawableById("DateLabel") as Text;
        if (Gregorian.info(Time.now(), Time.FORMAT_SHORT).day_of_week == 1) {
            date_view.setColor(Graphics.COLOR_RED);
        } else {
            date_view.setColor(Graphics.COLOR_WHITE);
        }
        date_view.setText(dateString);

        // Call the parent onUpdate function to redraw the layout
        View.onUpdate(dc);

        var center_x = dc.getWidth()/2;
        var center_y = dc.getHeight()/2;
        var center = [center_x, center_y];
        var hour_wfrac = hour + minute / 60.0;
        var h_angle = hour_wfrac * 2 * Math.PI / 12;
        var m_angle = minute * 2 * Math.PI / 60;

        var angle = -(m_angle/Math.PI) * 180 + 90;
        if (angle == 0) {
            angle = 360;
        }
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_BLACK);
        dc.setPenWidth(3);
        dc.drawArc(center[0], center[1], dc.getWidth()/2, Graphics.ARC_CLOCKWISE, angle + 30, angle);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.setPenWidth(2);
        var radius_x = dc.getWidth()/2;
        var radius_y = dc.getHeight()/2;
        for (var h = 0; h < 12; h++) {
                var tack_origin_x = Math.cos(h * 2 * Math.PI / 12)*radius_x;
                var tack_origin_y = Math.sin(h * 2 * Math.PI / 12)*radius_y;
            if (h%3 == 0) {
                dc.setPenWidth(4);
                var tack_fraction = 0.075;
                dc.drawLine(center_x + tack_origin_x*(1-tack_fraction), center_y + tack_origin_y*(1-tack_fraction), center_x + tack_origin_x,  center_y + tack_origin_y);
            } else {
                dc.setPenWidth(2);
                var tack_fraction = 0.075;
                dc.drawLine(center_x + tack_origin_x*(1-tack_fraction), center_y + tack_origin_y*(1-tack_fraction), center_x + tack_origin_x,  center_y + tack_origin_y);
            }
        }


        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.setPenWidth(8);
        drawHandCoordinates(dc, center, h_angle, (0.67*radius_x).toNumber(), 0, 8);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        drawHandCoordinates(dc, center, m_angle, (0.95*radius_x).toNumber(), 0, 8);

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.fillCircle(center_x, center_y, 9);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
        dc.fillCircle(center_x, center_y, 8);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.fillCircle(center_x, center_y, 5);

    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
    }

    // The user has just looked at their watch. Timers and animations may be started here.
    function onExitSleep() as Void {
    }

    // Terminate any active timers and prepare for slow updates.
    function onEnterSleep() as Void {
    }

    private function drawHandCoordinates(dc as Graphics.Dc, centerPoint as Array<Number>, angle as Float, handLength as Number, tailLength as Number, width as Number){
        // Map out the coordinates of the watch hand
        var coords = [[-(width / 2), tailLength],
                      [-(width / 2), -handLength],
                      [0, -handLength],
                      [width / 2, -handLength],
                      [width / 2, tailLength],
                      [0, tailLength]
                      ];
        var result = new Array<[Numeric, Numeric]>[4];
        var cos = Math.cos(angle);
        var sin = Math.sin(angle);

        // Transform the coordinates
        var j = 0;
        for (var i = 0; i < coords.size(); i++) {
            var x = (coords[i][0] * cos) - (coords[i][1] * sin) + 0.5;
            var y = (coords[i][0] * sin) + (coords[i][1] * cos) + 0.5;

            if (i == 2 || i == 5) {
                dc.fillCircle(centerPoint[0] + x, centerPoint[1] + y, width/2);
            } else {
                result[j] = [centerPoint[0] + x, centerPoint[1] + y];
                j++;
            }
        }

        
        dc.fillPolygon(result);
    }
}
