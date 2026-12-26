/*
 * Copyright 2025 elementary, Inc. (https://elementary.io)
 * SPDX-License-Identifier: GPL-2.0-or-later
 */

/**
 * A widget containing a page, as well as top and/or bottom bars
 *
 * @since 7.7.0
 */
[Version (since = "7.7.0")]
public class Granite.ToolBox : Gtk.Widget, Gtk.Accessible {
    private Gtk.Widget _content;

    /**
     * The child widget for the content area
     */
    public Gtk.Widget content {
        get {
            return _content;
        }

        set {
            return_if_fail (content == null);
            return_if_fail (value.parent == null);

            _content = value;
            page.append (_content);
        }
    }

    private Gtk.Box bottom_box;
    // Holds the content, so that there is something to paint behind its margins when the window is see-through
    private Gtk.Box page;
    private Gtk.Box top_box;
    private Gtk.WindowHandle top_handle;

    class construct {
        set_css_name ("toolbox");
        set_accessible_role (GROUP);
        set_layout_manager_type (typeof (Gtk.BoxLayout));
    }

    construct {
        var layout_manager = (Gtk.BoxLayout) get_layout_manager ();
        layout_manager.orientation = VERTICAL;

        top_box = new Gtk.Box (VERTICAL, 0);
        top_box.add_css_class ("top");

        top_handle = new Gtk.WindowHandle () {
            child = top_box
        };

        bottom_box = new Gtk.Box (VERTICAL, 0);
        bottom_box.add_css_class ("bottom");

        var bottom_handle = new Gtk.WindowHandle () {
            child = bottom_box
        };

        page = new Gtk.Box (VERTICAL, 0);
        page.add_css_class ("page");

        top_handle.set_parent (this);
        page.insert_after (this, top_handle);
        bottom_handle.insert_after (this, page);

        // Under Stained Glass the page reaches from bar to bar, however short the content
        var granite_settings = Granite.Settings.get_default ();
        page.vexpand = granite_settings.stained_glass;
        granite_settings.notify["stained-glass"].connect (update_page);

        map.connect (mark_glass_window);
    }

    private void update_page () {
        page.vexpand = Granite.Settings.get_default ().stained_glass;
    }

    // The page filling the ToolBox says nothing about whether the ToolBox wants to grow in its own parent
    protected override void compute_expand_internal (out bool hexpand, out bool vexpand) {
        hexpand = false;
        vexpand = false;
        for (var child = get_first_child (); child != null; child = child.get_next_sibling ()) {
            var widget = child == page ? _content : child;
            if (widget != null) {
                hexpand = hexpand || widget.compute_expand (HORIZONTAL);
                vexpand = vexpand || widget.compute_expand (VERTICAL);
            }
        }
    }

    /* A window made of a sidebar and a page, both of them ToolBoxes, has everything Stained Glass needs to let the
     * window itself be see-through. The class does nothing under Watson.
     */
    private void mark_glass_window () {
        var paned = parent as Gtk.Paned;
        if (paned == null || !(paned.parent is Gtk.Window) || !has_css_class ("sidebar")) {
            return;
        }

        var other = paned.start_child == this ? paned.end_child : paned.start_child;
        if (other is Granite.ToolBox) {
            paned.parent.add_css_class ("glass");
        }
    }

    ~ToolBox () {
        while (get_first_child () != null) {
            get_first_child ().unparent ();
        }
    }

    /**
     * Adds a top bar to #this
     *
     * Top bars can be dragged to move the window, equivalent to putting them into a {@link Gtk.WindowHandle}
     */
    public void add_top_bar (Gtk.Widget widget) requires (widget.parent == null) {
        top_box.append (widget);
    }

    /**
     * Adds a bottom bar to #this
     *
     * bottom bars can be dragged to move the window, equivalent to putting them into a {@link Gtk.WindowHandle}
     */
    public void add_bottom_bar (Gtk.Widget widget) requires (widget.parent == null) {
        bottom_box.append (widget);
    }

    /**
     * Remove a previously added child from #this
     */
    public void remove (Gtk.Widget widget) {
        var parent = widget.get_parent ();
        if (parent == top_box || parent == bottom_box) {
            ((Gtk.Box) parent).remove (widget);
            return;
        }

        if (widget == content) {
            page.remove (widget);
        }
    }
}
