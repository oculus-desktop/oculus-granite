sassc = find_program('sassc')

sassc_opts = [ '-a', '-M', '-t', 'compact' ]

gtk_stylesheet_deps = custom_target(
    'Gtk.scss',
    input: 'Index.scss',
    output: 'gtk.css',
    command: [
        sassc,
        sassc_opts,
        '@INPUT@',
        '@OUTPUT@',
    ],
    install: true,
    install_dir: get_option('datadir') / 'themes' / 'Granite' / 'gtk-4.0',
    build_always_stale: true
)

gtk_stylesheet_dark_deps = custom_target(
    'Gtk-dark.scss',
    input: 'Index.scss',
    output: 'gtk-dark.css',
    command: [
        sassc,
        sassc_opts,
        '@INPUT@',
        '@OUTPUT@',
    ],
    install: true,
    install_dir: get_option('datadir') / 'themes' / 'Granite' / 'gtk-4.0',
    build_always_stale: true
)

classic_stylesheet_deps = custom_target(
    'classic.css',
    input: 'Classic/Classic.scss',
    output: 'classic.css',
    command: [
        sassc,
        sassc_opts,
        '@INPUT@',
        '@OUTPUT@',
    ],
    build_always_stale: true
)

classic_dark_stylesheet_deps = custom_target(
    'classic-dark.css',
    input: 'Classic/Classic-dark.scss',
    output: 'classic-dark.css',
    command: [
        sassc,
        sassc_opts,
        '@INPUT@',
        '@OUTPUT@',
    ],
    build_always_stale: true
)

stylesheet_resource = gnome.compile_resources(
    'styles-resource',
    'styles.gresource.xml',
    source_dir: [
        meson.current_build_dir(),
        meson.current_source_dir(),
    ],
    dependencies: [
        classic_stylesheet_deps,
        classic_dark_stylesheet_deps
    ]
)
