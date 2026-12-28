style_manager_test = executable(
    'style-manager-test',
    'StyleManagerTest.vala',
    dependencies: libgranite_dep,
    build_by_default: false
)

# Needs a display
test('style-manager', style_manager_test, protocol: 'tap')

# The code under test is internal to the library, so it is compiled into the test
joined_menus_sources = []
foreach source : ['JoinedMenus.vala', 'JoinedMenusScrolled.c']
    joined_menus_sources += configure_file(input: '../lib' / source, output: source, copy: true)
endforeach

joined_menus_test = executable(
    'joined-menus-test',
    'JoinedMenusTest.vala',
    joined_menus_sources,
    dependencies: [libgranite_deps, meson.get_compiler('c').find_library('m')],
    build_by_default: false
)

# Needs a display
test('joined-menus', joined_menus_test, protocol: 'tap')
