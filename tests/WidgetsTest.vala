/*
 * SPDX-License-Identifier: LGPL-3.0-or-later
 * SPDX-FileCopyrightText: 2026 Oculus Desktop
 */

// The widgets through their public API, as an app uses them.

void collect (Gtk.Widget root, Type type, GenericArray<Gtk.Widget> into) {
    if (root.get_type ().is_a (type)) {
        into.add (root);
    }
    for (var child = root.get_first_child (); child != null; child = child.get_next_sibling ()) {
        collect (child, type, into);
    }
}

GenericArray<Gtk.Widget> all (Gtk.Widget root, Type type) {
    var found = new GenericArray<Gtk.Widget> ();
    collect (root, type, found);
    return found;
}

string[] labels (Gtk.Widget root) {
    string[] texts = {};
    var found = all (root, typeof (Gtk.Label));
    foreach (unowned var label in found.data) {
        texts += ((Gtk.Label) label).label;
    }
    return texts;
}

Gtk.Label label_saying (Gtk.Widget root, string text) {
    var found = all (root, typeof (Gtk.Label));
    foreach (unowned var label in found.data) {
        if (((Gtk.Label) label).label == text) {
            return (Gtk.Label) label;
        }
    }
    error ("no label “%s”", text);
}

void test_box_and_bin () {
    var box = new Granite.Box (VERTICAL);
    assert (box.has_css_class ("border-spacing-single"));
    box.child_spacing = DOUBLE;
    assert (box.has_css_class ("border-spacing-double") && !box.has_css_class ("border-spacing-single"));
    box.child_spacing = NONE;
    assert (!box.has_css_class ("border-spacing-double"));
    box.child_spacing = HALF;
    assert (box.has_css_class ("border-spacing-half"));
    box.child_spacing = LINKED;
    assert (box.has_css_class ("linked"));
    box.has_frame = true;
    assert (box.has_frame);
    box.has_frame = false;
    assert (!box.has_frame);

    var bin = new Granite.Bin ();
    var first = new Gtk.Label ("first");
    var second = new Gtk.Label ("second");
    bin.child = first;
    assert (first.parent == bin);
    bin.child = second;
    assert (first.parent == null && second.parent == bin);
    bin.has_frame = true;
    assert (bin.has_frame);
    bin.has_frame = false;
    assert (!bin.has_frame);
    bin.child = null;
    assert (second.parent == null);
}

void test_header_label () {
    var entry = new Gtk.Entry ();
    var header = new Granite.HeaderLabel ("Network") { mnemonic_widget = entry };
    assert (header.has_css_class ("title-4"));
    header.size = H1;
    assert (header.has_css_class ("title-1") && !header.has_css_class ("title-4"));
    header.size = H2;
    header.size = H3;
    assert (header.has_css_class ("title-3") && !header.has_css_class ("title-2"));
    header.label = "Wi-Fi";
    assert (label_saying (header, "Wi-Fi").mnemonic_widget == entry);

    assert (header.secondary_text == null);
    header.secondary_text = "Connected";
    header.xalign = 1;
    assert (label_saying (header, "Connected").xalign == 1);
    header.secondary_text = "Offline";
    assert (header.secondary_text == "Offline");
    header.secondary_text = "";
    assert (header.secondary_text == null && labels (header).length == 1);
}

void test_accel_label () {
    var label = new Granite.AccelLabel ("Save", "<Control><Shift>s");
    assert (string.joinv (",", labels (label)) == "Save,Shift,Ctrl,S");
    label.label = "Save As";
    label.accel_string = "F12";
    assert (string.joinv (",", labels (label)) == "Save As,F12");

    var app = (Gtk.Application) GLib.Application.get_default ();
    app.set_accels_for_action ("app.quit", { "<Control>q" });
    var quit = new Granite.AccelLabel.from_action_name ("Quit", "app.quit");
    assert (quit.accel_string == "<Control>q");
}

void test_placeholder () {
    var placeholder = new Granite.Placeholder ("No Mail");
    var image = (Gtk.Image) all (placeholder, typeof (Gtk.Image))[0];
    assert (!image.visible);
    placeholder.description = "Add an account";
    placeholder.icon = new ThemedIcon ("mail-unread");
    assert (image.visible && label_saying (placeholder, "Add an account").visible);
    placeholder.description = "";
    assert (!label_saying (placeholder, "").visible);

    var clicked = false;
    var button = placeholder.append_button (new ThemedIcon ("list-add"), "New Account", "Sign in");
    button.clicked.connect (() => clicked = true);
    button.clicked ();
    assert (clicked && button.parent.visible);
    label_saying (button, "New Account");
    label_saying (button, "Sign in");
}

void test_message_dialog () {
    var dialog = new Granite.MessageDialog.with_image_from_icon_name ("Delete?", "For good", "edit-delete");
    assert (dialog.primary_text == "Delete?" && dialog.title == "Delete?" && dialog.secondary_text == "For good");
    assert (((ThemedIcon) dialog.image_icon).names[0] == "edit-delete");
    dialog.badge_icon = new ThemedIcon ("dialog-warning");
    assert (((ThemedIcon) dialog.badge_icon).names[0] == "dialog-warning");
    assert (dialog.get_widget_for_response (Gtk.ResponseType.CLOSE) != null);

    dialog.custom_bin.append (new Gtk.CheckButton ());
    dialog.show_error_details ("first failure");
    dialog.show_error_details ("disk full");
    assert (all (dialog, typeof (Gtk.Expander)).length == 1);
    var expander = (Gtk.Expander) all (dialog, typeof (Gtk.Expander))[0];
    expander.expanded = true;
    label_saying (expander, "disk full");
    dialog.destroy ();

    var cancel = new Granite.MessageDialog ("a", "b", new ThemedIcon ("x"), Gtk.ButtonsType.CANCEL);
    assert (cancel.get_widget_for_response (Gtk.ResponseType.CANCEL) != null);
    var extra = (Gtk.Button) cancel.add_button ("Go", 7);
    assert (cancel.get_widget_for_response (7) == extra);
    cancel.destroy ();
}

void test_switch_model_button () {
    var button = new Granite.SwitchModelButton ("Night Light");
    var toggle = (Gtk.Switch) all (button, typeof (Gtk.Switch))[0];
    button.active = true;
    assert (toggle.active);
    toggle.active = false;
    assert (!button.active);
    button.text = "Night";
    label_saying (button, "Night");
    button.description = "Warmer colors";
    var revealer = (Gtk.Revealer) all (button, typeof (Gtk.Revealer))[0];
    button.active = true;
    assert (revealer.reveal_child);
    button.description = "Cooler colors";
    assert (all (button, typeof (Gtk.Revealer)).length == 1);
    button.description = null;
    assert (all (button, typeof (Gtk.Revealer)).length == 0);
    button.description = "";
    button.description = "Back again";
    assert (((Gtk.Revealer) all (button, typeof (Gtk.Revealer))[0]).reveal_child);
}

void test_list_item () {
    var item = new Granite.ListItem () { text = "Item" };
    item.description = "";
    assert (all (item, typeof (Gtk.Label)).length == 1);
    item.description = "First";
    item.description = "Second";
    label_saying (item, "Second");
    assert (all (item, typeof (Gtk.Label)).length == 2);
    item.description = null;
    item.description = "";
    assert (all (item, typeof (Gtk.Label)).length == 1);
}

void test_tool_box () {
    var tools = new Granite.ToolBox ();
    var content = new Gtk.Label ("content");
    var top = new Gtk.Button ();
    var bottom = new Gtk.Button ();
    tools.content = content;
    tools.add_top_bar (top);
    tools.add_bottom_bar (bottom);
    assert (tools.content == content && content.parent == tools);
    assert (top.parent.has_css_class ("top") && bottom.parent.has_css_class ("bottom"));
    tools.remove (top);
    tools.remove (bottom);
    tools.remove (content);
    assert (top.parent == null && bottom.parent == null && content.parent == null);
}

void test_validated_entry () {
    var entry = new Granite.ValidatedEntry () { min_length = 3 };
    entry.text = "ab";
    assert (!entry.is_valid && entry.has_css_class ("error"));
    assert (entry.secondary_icon_name == "process-error-symbolic");
    entry.text = "abc";
    assert (entry.is_valid && !entry.has_css_class ("error"));
    entry.text = "";
    assert (entry.secondary_icon_name == null);

    try {
        var digits = new Granite.ValidatedEntry.from_regex (new Regex ("^[0-9]+$"));
        digits.text = "12a";
        assert (!digits.is_valid);
        digits.text = "12";
        assert (digits.is_valid);
    } catch (RegexError e) {
        error ("%s", e.message);
    }
}

void test_back_button () {
    var back = new Granite.BackButton ("Accounts");
    label_saying (back, "Accounts");
    back.label = "Home";
    label_saying (back, "Home");
    assert (back.action_name == "navigation.pop" && "Alt" in back.tooltip_markup);
}

void test_time_picker () {
    var picker = new Granite.TimePicker.with_format ("%I:%M %p", "%H:%M");
    var changed = 0;
    picker.time_changed.connect (() => changed++);
    picker.time = new DateTime.local (2026, 1, 2, 15, 7, 0);
    assert (picker.text == "15:07" || picker.text == "03:07 PM");
    assert (picker.time.get_hour () == 15 && changed == 0);
}

int main (string[] args) {
    if (!Gtk.init_check ()) {
        return 77;
    }
    Granite.init ();
    Test.init (ref args);
    Log.set_always_fatal (LogLevelFlags.LEVEL_ERROR | LogLevelFlags.LEVEL_CRITICAL);

    var app = new Gtk.Application ("io.elementary.granite.Test", ApplicationFlags.NON_UNIQUE);
    try {
        app.register ();
    } catch (Error e) {
        error ("%s", e.message);
    }

    Test.add_func ("/granite/box-and-bin", test_box_and_bin);
    Test.add_func ("/granite/header-label", test_header_label);
    Test.add_func ("/granite/accel-label", test_accel_label);
    Test.add_func ("/granite/placeholder", test_placeholder);
    Test.add_func ("/granite/message-dialog", test_message_dialog);
    Test.add_func ("/granite/switch-model-button", test_switch_model_button);
    Test.add_func ("/granite/list-item", test_list_item);
    Test.add_func ("/granite/tool-box", test_tool_box);
    Test.add_func ("/granite/validated-entry", test_validated_entry);
    Test.add_func ("/granite/back-button", test_back_button);
    Test.add_func ("/granite/time-picker", test_time_picker);
    return Test.run ();
}
