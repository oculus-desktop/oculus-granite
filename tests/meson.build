libm = meson.get_compiler('c').find_library('m')

# One at a time: they share a display, where one test's menus take the pointer from another's
foreach name : ['Services', 'Widgets', 'SourceList', 'DynamicNotebook']
    test(
        name.to_lower(),
        executable('test-' + name.to_lower(), name + 'Test.vala', 'Common.vala',
                   dependencies: [libgranite_dep, libm], build_by_default: false),
        env: ['GSETTINGS_BACKEND=memory'],
        timeout: 90,
        is_parallel: false,
    )
endforeach

# The demo's pages, without the application around them
test(
    'demo',
    executable('test-demo', 'DemoTest.vala', 'Common.vala', demo_views,
               dependencies: [libgranite_dep, libm], build_by_default: false),
    env: ['GSETTINGS_BACKEND=memory'],
    timeout: 90,
    is_parallel: false,
)
