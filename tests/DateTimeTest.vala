/*
 * SPDX-License-Identifier: LGPL-3.0-or-later
 * SPDX-FileCopyrightText: 2026 Oculus Desktop
 */

// Date and time wording, and the accelerator and colour helpers.

void test_formats () {
    assert (Granite.DateTime.get_default_time_format () == "%H:%M");
    assert (Granite.DateTime.get_default_time_format (false, true) == "%H:%M:%S");
    assert (Granite.DateTime.get_default_time_format (true) == "%-l:%M %p");
    assert (Granite.DateTime.get_default_time_format (true, true) == "%-l:%M:%S %p");

    assert (Granite.DateTime.get_default_date_format (true, true, true) == "%a, %b %e, %Y");
    assert (Granite.DateTime.get_default_date_format (false, true, true) == "%b %e %Y");
    assert (Granite.DateTime.get_default_date_format (false, false, true) == "%Y");
    assert (Granite.DateTime.get_default_date_format (false, true, false) == "%b %e");
    assert (Granite.DateTime.get_default_date_format (true, false, true) == "%a %Y");
    assert (Granite.DateTime.get_default_date_format (true, false, false) == "%a");
    assert (Granite.DateTime.get_default_date_format (true, true, false) == "%a, %b %e");
    assert (Granite.DateTime.get_default_date_format (false, false, false) == "%b");
}

void test_durations () {
    assert (Granite.DateTime.seconds_to_time (0) == "00:00");
    assert (Granite.DateTime.seconds_to_time (75) == "01:15");
    assert (Granite.DateTime.seconds_to_time (-75) == "-1:15");
    assert (Granite.DateTime.seconds_to_time (3 * 3600 + 5 * 60 + 7) == "3:05:07");
    assert (Granite.DateTime.seconds_to_time (-3600) == "-1:00:00");
}

string relative (DateTime when) {
    return Granite.DateTime.get_relative_datetime (when);
}

void test_relative () {
    var now = new DateTime.now_local ();
    assert (relative (new DateTime.from_unix_utc (0)) == "Never");
    assert (relative (now.add_days (-1)) == "Yesterday");
    assert (relative (now.add_days (1)) == "Tomorrow");
    assert (relative (now.add_days (-3)) == now.add_days (-3).format ("%a"));
    assert (relative (now.add_years (-2)) == now.add_years (-2).format ("%x"));
    var far = now.add_days (now.get_day_of_year () > 180 ? -40 : 40);
    assert (relative (far) == far.format ("%b %e"));

    // Only meaningful where the shifted time is still today
    var soon = now.add_seconds (-5);
    if (Granite.DateTime.is_same_day (soon, now)) {
        assert (relative (soon) == "Now");
    }
    var earlier = now.add_minutes (-5);
    if (Granite.DateTime.is_same_day (earlier, now)) {
        assert (relative (earlier) == "5m ago");
    }
    var hours = now.add_minutes (-125);
    if (Granite.DateTime.is_same_day (hours, now)) {
        assert (relative (hours) == "2h ago");
    }
    var shortly = now.add_seconds (10 * 60 + 30);
    if (Granite.DateTime.is_same_day (shortly, now)) {
        assert (relative (shortly) == "in 10m");
    }
    var later = now.add_minutes (185);
    if (Granite.DateTime.is_same_day (later, now)) {
        assert (relative (later) == "in 3h");
    }
}

void test_accels () {
    assert (Granite.accel_to_string (null) == "");
    assert (Granite.accel_to_string ("<Super><Shift><Control><Alt>a") == "Super + Shift + Ctrl + Alt + A");
    string[] keys = {
        "Up", "Down", "Left", "Right", "Alt_L", "Alt_R", "backslash", "Control_R", "Control_L", "minus", "plus",
        "equal", "Return", "Shift_L", "Shift_R"
    };
    string[] words = {
        "↑", "↓", "←", "→", "Left Alt", "Right Alt", "\\", "Right Ctrl", "Left Ctrl", "Minus", "Plus", "Equals",
        "Enter", "Left Shift", "Right Shift"
    };
    for (int i = 0; i < keys.length; i++) {
        assert (Granite.accel_to_string (keys[i]) == words[i]);
    }

    assert (Granite.markup_accel_tooltip (null) == "");
    assert (Granite.markup_accel_tooltip ({}, "Save") == "Save");
    var tooltip = Granite.markup_accel_tooltip ({ "<Control>s", "", "<Control>s", "F2" }, "Save");
    // The same keys are only named once
    assert (tooltip == "Save\n" + Granite.TOOLTIP_SECONDARY_TEXT_MARKUP.printf ("Ctrl + S, F2"));
}

void test_contrast () {
    Gdk.RGBA navy = { 0.0f, 0.0f, 0.3f, 1.0f };
    Gdk.RGBA cream = { 1.0f, 0.98f, 0.9f, 1.0f };
    assert (Granite.contrasting_foreground_color (navy).red == 1.0f);
    assert (Granite.contrasting_foreground_color (cream).red == 0.0f);
}

int main (string[] args) {
    Environment.set_variable ("TZ", "UTC", true);
    Test.init (ref args);
    Log.set_always_fatal (LogLevelFlags.LEVEL_ERROR | LogLevelFlags.LEVEL_CRITICAL);
    Test.add_func ("/granite/datetime/formats", test_formats);
    Test.add_func ("/granite/datetime/durations", test_durations);
    // Accelerator names and the desktop's clock setting both need a display and its schemas
    if (Gtk.init_check ()) {
        Test.add_func ("/granite/datetime/relative", test_relative);
        Test.add_func ("/granite/accels", test_accels);
        Test.add_func ("/granite/contrast", test_contrast);
    }
    return Test.run ();
}
