test(
    'datetime',
    executable('test-datetime', 'DateTimeTest.vala', dependencies: libgranite_dep, build_by_default: false),
    env: ['GSETTINGS_BACKEND=memory'],
)

test(
    'widgets',
    executable('test-widgets', 'WidgetsTest.vala', dependencies: libgranite_dep, build_by_default: false),
    env: ['GSETTINGS_BACKEND=memory'],
)

test(
    'services',
    executable('test-services', 'ServicesTest.vala', dependencies: libgranite_dep, build_by_default: false),
    timeout: 90,
)

if get_option('demo')
    test(
        'demo',
        executable('test-demo', demo_sources, demo_resources, 'DemoTest.vala',
                   dependencies: [libgranite_dep, dependency('shumate-1.0')], build_by_default: false),
        env: ['GSETTINGS_BACKEND=memory'],
        timeout: 90,
    )
endif
